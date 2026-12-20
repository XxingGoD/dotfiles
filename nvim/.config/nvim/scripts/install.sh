#!/usr/bin/env bash
set -euo pipefail
# Supported package managers: pacman, apt-get, dnf.

usage() {
	cat <<'EOF'
Starlight / Neovim · Linux 安装器
用法：bash scripts/install.sh [选项]

  --dry-run       仅预览，不写文件、不联网
  -y, --yes       按计划执行，适合无人值守安装
  --deps          使用发行版包管理器安装依赖（Arch / Debian / Ubuntu / Fedora）
  --link          软链接到当前仓库（默认）
  --copy          安装独立副本
  --target DIR    指定配置目录（默认 $XDG_CONFIG_HOME/nvim）
  --no-bootstrap  只部署配置，不下载插件、解析器和开发工具
  --no-color      禁用颜色，也可设置 NO_COLOR
  -h, --help      显示帮助

已有配置会备份到目标旁边。插件和 Mason 使用当前用户的 nvim 数据目录，
不会改写 shell 启动文件。自定义路径不会改变 nvim 默认加载的位置。
EOF
}

mode='link'
bootstrap=1
deps=0
yes=0
dry=0
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target=$config_home/nvim
while (($#)); do
	case $1 in
		--link) mode='link' ;;
		--copy) mode=copy ;;
		--target) [[ -n ${2:-} && $2 != -* ]] || { echo '--target 需要目录' >&2; exit 2; }; target=$2; shift ;;
		--deps) deps=1 ;;
		--no-bootstrap) bootstrap=0 ;;
		--dry-run) dry=1 ;;
		-y|--yes) yes=1 ;;
		--no-color) NO_COLOR=1 ;;
		-h|--help) usage; exit 0 ;;
		*) printf '未知选项：%s\n' "$1" >&2; usage >&2; exit 2 ;;
	esac
	shift
done

distro=unknown
if [[ -r /etc/os-release ]]; then
	. /etc/os-release
	case ${ID:-} in
		arch|arched) distro=arch ;;
		ubuntu) distro=ubuntu ;;
		debian) distro=debian ;;
		fedora) distro=fedora ;;
	esac
fi
pkg_cmd=()
if [[ $distro == arch ]]; then
	pkg_cmd=(pacman -S --needed)
elif [[ $distro == ubuntu || $distro == debian ]]; then
	pkg_cmd=(env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends)
elif [[ $distro == fedora ]]; then
	pkg_cmd=(dnf install -y --setopt=install_weak_deps=False)
fi

arch=$(uname -m)
case $arch in
	x86_64) tool_arch=x86_64 ;;
	aarch64|arm64) tool_arch=aarch64 ;;
	*) die "不支持的架构：$arch" ;;
esac
tool_dir=${XDG_DATA_HOME:-$HOME/.local/share}/nvim/tools
tool_bin=${XDG_BIN_HOME:-$HOME/.local/bin}
jdtls_snapshot_url='https://download.eclipse.org/jdtls/snapshots/jdt-language-server-1.65.0-202612181942.tar.gz'
jdtls_snapshot_sha='29becc8e0402581c1053f12b0edcfed51c941532dd60cebfd47987448f441a88'

blue='' cyan='' green='' red='' gold='' reset=''
if [[ -t 1 && ${TERM:-dumb} != dumb && ! -v NO_COLOR ]]; then
	blue=$'\e[1;38;5;111m' cyan=$'\e[38;5;117m' green=$'\e[38;5;150m'
	red=$'\e[38;5;210m' gold=$'\e[38;5;222m' reset=$'\e[0m'
fi
step() { printf '\n  %s%s / 04%s  %s%s%s\n' "$cyan" "$1" "$reset" "$blue" "$2" "$reset"; }
info() { printf '  %s│%s  %s\n' "$cyan" "$reset" "$*"; }
ok()   { printf '  %s✓%s  %s\n' "$green" "$reset" "$*"; }
warn() { printf '  %s!%s  %s\n' "$gold" "$reset" "$*" >&2; }
die()  { printf '  %s×%s  %s\n' "$red" "$reset" "$*" >&2; exit 1; }

script=$(realpath -- "${BASH_SOURCE[0]}")
source_dir=$(dirname -- "$(dirname -- "$script")")
[[ -f $source_dir/init.lua && -f $source_dir/lazy-lock.json ]] || die '请从完整的 nvim 配置目录运行。'
# Resolve the parent only: the final symlink is itself the item to back up.
name=$(basename -- "$target")
[[ $name != / && $name != . && $name != .. ]] || die '不能以根目录或相对目录标记作为目标。'
parent=$(realpath -m -- "$(dirname -- "$target")")
target=${parent%/}/$name
home=$(realpath -- "$HOME")
[[ $target != "$home" && $home != "$target/"* && $target != "$(realpath -m -- "$config_home")" ]] || die '拒绝替换主目录或整个配置目录。'
[[ $target != "$source_dir/"* && $source_dir != "$target/"* ]] || die '源和目标不能互相包含。'

printf '\n  %s╭── ✦  STARLIGHT%s\n  %s╰──%s %sNEOVIM%s  /  安装向导\n' "$cyan" "$reset" "$cyan" "$reset" "$blue" "$reset"
step 01 '安装计划'
info "来源  $source_dir"
info "目标  $target"
if [[ $mode == link ]]; then info '方式  软链接 · 跟随仓库更新'; else info '方式  独立副本'; fi
if ((bootstrap)); then info '组件  Lazy · Tree-sitter · Mason'; else info '组件  仅配置文件'; fi
case $distro in
	arch)
		packages=(base-devel git curl wget unzip tar gzip ripgrep fd python python-pip python-pynvim go jdk21-openjdk lazygit zoxide wl-clipboard ttf-jetbrains-mono-nerd diffutils xz sudo)
		;;
	ubuntu|debian)
		packages=(git curl wget build-essential unzip tar gzip ripgrep fd-find python3 python3-pip python3-venv python3-pynvim golang-go openjdk-21-jdk-headless zoxide wl-clipboard fonts-jetbrains-mono diffutils xz-utils)
		if apt-cache show lazygit >/dev/null 2>&1; then packages+=(lazygit); fi
		;;
	fedora)
		packages=(git curl wget2 make gcc gcc-c++ unzip tar gzip ripgrep fd-find python3 python3-pip python3-devel python3-neovim golang java-latest-openjdk-devel lazygit zoxide wl-clipboard jetbrains-mono-fonts-all diffutils xz sudo)
		;;
esac
if ((deps)); then
	((${#pkg_cmd[@]})) || die '--deps 仅支持 Arch / Debian / Ubuntu / Fedora。'
	info "系统依赖  ${packages[*]}"
fi

plan=install
if [[ $target -ef $source_dir ]]; then
	if [[ $mode == link || ! -L $target ]]; then plan=keep; fi
elif [[ $mode == copy && -d $target && ! -L $target ]] && diff -qr --no-dereference -- "$source_dir" "$target" >/dev/null; then
	plan=keep
fi
if [[ $plan == keep ]]; then
	ok '已是当前配置，无需替换。'
elif [[ -e $target || -L $target ]]; then
	if [[ ! -L $target && ! -f $target/init.lua && ! -f $target/init.vim ]]; then
		[[ -d $target && -z $(ls -A -- "$target") ]] || die '拒绝替换无法识别的非 Neovim 路径。'
	fi
	plan=backup
	warn "原配置将保留为 $target.backup-时间戳-进程号"
fi
if ((dry)); then info '预览结束 · 未做任何更改'; exit 0; fi
if ((!yes)); then
	[[ -t 0 ]] || die '非交互安装请显式传入 --yes。'
	printf '\n  %s继续安装？%s [y/N] ' "$gold" "$reset"
	read -r reply || exit 1
	[[ $reply =~ ^([yY]|[yY][eE][sS])$ ]] || { info '已取消'; exit 0; }
fi

step 02 '检查运行环境'
if ((deps)); then
	args=("${pkg_cmd[@]}")
	if [[ $distro == arch ]]; then args+=(--noconfirm); fi
	if [[ ${#args[@]} -eq 0 ]]; then die '无可用包管理器。'; fi
	if [[ $distro == ubuntu || $distro == debian ]]; then
		if [[ $(id -u) -eq 0 ]]; then
			apt-get update -qq
		else
			command -v sudo >/dev/null || die '缺少 sudo；请用 root 运行或安装 sudo。'
			sudo apt-get update -qq
		fi
	elif [[ $distro == arch ]]; then
		if [[ $(id -u) -eq 0 ]]; then
			pacman -Sy --noconfirm >/dev/null
		else
			command -v sudo >/dev/null || die '缺少 sudo；请用 root 运行或安装 sudo。'
			sudo pacman -Sy --noconfirm >/dev/null
		fi
	fi
	if [[ $(id -u) -eq 0 ]]; then
		"${args[@]}" "${packages[@]}"
	else
		command -v sudo >/dev/null || die '缺少 sudo；请用 root 运行或安装 sudo。'
		sudo "${args[@]}" "${packages[@]}"
	fi
fi
if ((bootstrap)); then
	mkdir -p -- "$tool_dir" "$tool_bin"
	if command -v fdfind >/dev/null && ! command -v fd >/dev/null; then
		ln -sfn -- "$(command -v fdfind)" "$tool_bin/fd"
		export PATH="$tool_bin:$PATH"
	fi
	missing=()
	for tool in git curl unzip tar gzip make cc python3; do
		command -v "$tool" >/dev/null || missing+=("$tool")
	done
	if ! command -v wget >/dev/null && ! command -v wget2 >/dev/null; then missing+=(wget); fi
	((${#missing[@]} == 0)) || die "缺少 ${missing[*]}。Ubuntu/Debian/Arch/Fedora 可加 --deps，或用 --no-bootstrap 仅部署配置。"
	if command -v nvim >/dev/null; then
		version=$(nvim --version)
		if [[ $version =~ ^NVIM\ v([0-9]+)\.([0-9]+) ]] && ((10#${BASH_REMATCH[1]} > 0 || 10#${BASH_REMATCH[2]} >= 12)); then
			true
		else
			version=''
		fi
	else
		version=''
	fi
	if [[ -z $version ]]; then
		info '未找到 Neovim 0.12+，准备安装官方 v0.13.0 Linux 压缩包…'
		if [[ $tool_arch == x86_64 ]]; then
			asset="nvim-linux-x86_64.tar.gz"
			sha="c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0"
		else
			asset="nvim-linux-arm64.tar.gz"
			sha="2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8"
		fi
		nvdir=$tool_dir/nvim-v0.13.0
		url="https://github.com/neovim/neovim/releases/download/v0.13.0/$asset"
		mkdir -p "$nvdir"
		if [[ ! -x $nvdir/bin/nvim ]]; then
			tmpnv=$(mktemp -- "$nvdir.XXXXXXX.tar.gz")
			curl -fsSL --retry 2 "$url" -o "$tmpnv"
			printf '%s  %s\n' "$sha" "$tmpnv" | sha256sum -c -
			tar -xzf "$tmpnv" -C "$nvdir" --strip-components=1
			rm -f -- "$tmpnv"
		fi
		ln -sfn -- "$nvdir/bin/nvim" "$tool_bin/nvim"
		export PATH="$tool_bin:$nvdir/bin:$PATH"
		version=$(nvim --version)
	fi
	tsok=0
	if command -v tree-sitter >/dev/null; then
		tsver=$(tree-sitter --version 2>/dev/null | awk '{print $2}')
		if [[ $tsver =~ ^([0-9]+)\.([0-9]+) ]] && ((10#${BASH_REMATCH[1]} > 0 || 10#${BASH_REMATCH[2]} >= 26)); then
			tsok=1
		fi
	fi
	if ((!tsok)); then
		info '未找到 Tree-sitter CLI 0.26+，准备安装官方 v0.27.2 二进制…'
		if [[ $tool_arch == x86_64 ]]; then
			tsha='7ed56d152c52437397b9fcaa43cf341f49933cecc1ca291843f0d347c6e2cb3a'
			tsasset='tree-sitter-linux-x64.gz'
		else
			tsha='34fcc5c4fa7bdd2058a2a45a03b6eb9a49b03a93b6d52ec750f99b1516d98d33'
			tsasset='tree-sitter-linux-arm64.gz'
		fi
		if [[ ! -x $tool_dir/tree-sitter ]]; then
			tmpts=$(mktemp -- "$tool_dir/tree-sitter.XXXXXXX.gz")
			curl -fsSL --retry 2 "https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.2/$tsasset" -o "$tmpts"
			printf '%s  %s\n' "$tsha" "$tmpts" | sha256sum -c -
			gzip -dc -- "$tmpts" > "$tool_dir/tree-sitter"
			chmod +x "$tool_dir/tree-sitter"
			rm -f -- "$tmpts"
		fi
		ln -sfn -- "$tool_dir/tree-sitter" "$tool_bin/tree-sitter"
		export PATH="$tool_bin:$PATH"
		tsok=1
	fi
	nodeneed=1
	if command -v node >/dev/null; then
		nodever=$(node --version 2>/dev/null)
		if [[ $nodever =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+) ]] && {
			((10#${BASH_REMATCH[1]} > 22)) ||
				((10#${BASH_REMATCH[1]} == 22 && 10#${BASH_REMATCH[2]} > 22)) ||
				((10#${BASH_REMATCH[1]} == 22 && 10#${BASH_REMATCH[2]} == 22 && 10#${BASH_REMATCH[3]} >= 2))
		}; then nodeneed=0; fi
	fi
	if ((nodeneed)); then
		info '未找到 Node.js 22+，准备安装官方 v22.24.0 LTS…'
		if [[ $tool_arch == x86_64 ]]; then
			nodeasset='node-v22.24.0-linux-x64.tar.xz'
			nodesha='d97f6cf3dcda8aac8401ffc168b0e6b6debb387a10816752e40e4bc88de33fa2'
		else
			nodeasset='node-v22.24.0-linux-arm64.tar.xz'
			nodesha='2c80687029b236cb3db838be270e061391b6cee0bf32ac9aa303a3f15c405152'
		fi
		nodedir=$tool_dir/node-v22.24.0
		if [[ ! -x $nodedir/bin/node ]]; then
			tmpnode=$(mktemp -- "$tool_dir/node.XXXXXXX.tar.xz")
			curl -fsSL --retry 2 "https://nodejs.org/dist/v22.24.0/$nodeasset" -o "$tmpnode"
			printf '%s  %s\n' "$nodesha" "$tmpnode" | sha256sum -c -
			mkdir -p "$nodedir"
			tar -xJf "$tmpnode" -C "$nodedir" --strip-components=1
			rm -f -- "$tmpnode"
		fi
		ln -sfn -- "$nodedir/bin/node" "$tool_bin/node"
		ln -sfn -- "$nodedir/bin/npm" "$tool_bin/npm"
		ln -sfn -- "$nodedir/bin/npx" "$tool_bin/npx"
		export PATH="$tool_bin:$nodedir/bin:$PATH"
	fi
	if [[ ! -x $tool_dir/jdtls-1.65.0/bin/jdtls ]]; then
		info '准备 jdtls 1.65.0 独立快照（Mason 当前 registry 快照不可用）…'
		mkdir -p "$tool_dir/jdtls-1.65.0"
		tmpjdtls=$(mktemp -- "$tool_dir/jdtls.XXXXXXX.tar.gz")
		jdtls_ok=0
		for _ in 1 2 3; do
			rm -f -- "$tmpjdtls"
			if curl -fsSL --retry 3 --connect-timeout 15 --max-time 600 "$jdtls_snapshot_url" -o "$tmpjdtls" &&
				printf '%s  %s\n' "$jdtls_snapshot_sha" "$tmpjdtls" | sha256sum -c - &&
				tar -xzf "$tmpjdtls" -C "$tool_dir/jdtls-1.65.0"; then
				jdtls_ok=1
				break
			fi
		done
		rm -f -- "$tmpjdtls"
		((jdtls_ok)) || die 'jdtls 快照下载失败；请检查网络后重试。'
	fi
	export JDTLS_HOME="$tool_dir/jdtls-1.65.0"
	ok "${version%%$'\n'*}"
	if command -v node >/dev/null && command -v npm >/dev/null; then
		ok "Node $(node --version) / npm $(npm --version)"
	else
		missing+=(node npm)
	fi
	if command -v tree-sitter >/dev/null && ((tsok)); then
		ok "$(tree-sitter --version)"
	else
		missing+=(tree-sitter)
	fi
	((${#missing[@]} == 0)) || die "缺少 ${missing[*]}，无法完成初始化。"
	for tool in rg fd tree-sitter go java lazygit clice zoxide; do
		command -v "$tool" >/dev/null || warn "未找到 $tool，相关功能受限。"
	done
else
	info '跳过开发工具检查'
fi

mkdir -p -- "$parent"
work=$(mktemp -d -- "$parent/.nvim-install.XXXXXXXX")
backup=''
cleanup() {
	local status=$?
	if [[ -n $backup && ! -e $target && ! -L $target && ( -e $backup || -L $backup ) ]]; then
		mv -Tn -- "$backup" "$target" || warn "请手动恢复 $backup"
	fi
	rm -rf -- "$work"
	exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
step 03 '准备插件与开发工具'
if ((bootstrap)); then
	# Stage an independent copy so a failed startup or a Lazy lockfile write
	# cannot replace the active config or modify the checkout.
	cp -a -- "$source_dir" "$work/nvim"
	info '按锁文件补齐插件，等待解析器与 Mason 安装完成…'
	info '首次安装可能需要几分钟，不会清理已有插件。'
	if ! (cd "$work" && XDG_CONFIG_HOME="$work" NVIM_APPNAME=nvim GIT_TERMINAL_PROMPT=0 PATH="$tool_bin:$PATH" \
		nvim --headless -n -i NONE --cmd 'let g:starlight_install = 1' \
		'+lua dofile(vim.fn.stdpath("config") .. "/scripts/bootstrap.lua")' '+qa!') >"$work/bootstrap.log" 2>&1; then
		cat "$work/bootstrap.log" >&2
		die '组件安装失败，未切换配置。修复上方错误后可重新运行。'
	fi
	if ! grep -q '^STARLIGHT: ' "$work/bootstrap.log"; then
		cat "$work/bootstrap.log" >&2
		die '未收到 Neovim 完成确认，未切换配置。'
	fi
	grep '^STARLIGHT: ' "$work/bootstrap.log" | sed 's/^STARLIGHT: /     /'
	ok '插件、解析器和开发工具已就绪'
else
	info '已跳过联网初始化'
fi

step 04 '启用配置'
if [[ $plan != keep ]]; then
	if [[ $mode == link ]]; then ln -s -- "$source_dir" "$work/ready"; else cp -a -- "$source_dir" "$work/ready"; fi
	if [[ $plan == backup ]]; then
		backup=$target.backup-$(date +%Y%m%d-%H%M%S)-$$
		mv -Tn -- "$target" "$backup"
		[[ ! -e $target && ! -L $target ]] || die '备份路径冲突，未替换配置。'
		info "备份  $backup"
	fi
	mv -Tn -- "$work/ready" "$target"
	[[ ! -e $work/ready && ! -L $work/ready ]] || die '目标已被其他程序创建，未覆盖。'
fi
ok "配置就绪  $target"
if [[ $target == "$(realpath -m -- "$config_home")/nvim" ]]; then
	printf '\n  %s启动  nvim%s    Space ?  快捷键    Space ff  搜索\n\n' "$green" "$reset"
else
	info '自定义目录已部署；默认 nvim 配置路径未切换。'
fi
