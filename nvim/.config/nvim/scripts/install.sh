#!/usr/bin/env bash
set -euo pipefail
# Supported package managers: pacman, apt-get, dnf.

usage() {
	cat <<'EOF'
Starlight / Neovim · Linux 安装器
用法：bash scripts/install.sh [选项]

  --one-click     一键安装（--yes --deps）：系统依赖、Neovim、工具和配置
  --dry-run       仅预览，不写文件、不联网
  -y, --yes       按计划执行，适合无人值守安装
  --deps          安装系统依赖，缺少的开发工具使用校验过的官方发行包
  --link          软链接到当前仓库（默认）
  --copy          安装独立副本
  --target DIR    指定配置目录（默认 $XDG_CONFIG_HOME/nvim）
  --no-bootstrap  只部署配置，不下载插件、解析器和开发工具
  --no-color      禁用颜色，也可设置 NO_COLOR
  -h, --help      显示帮助

支持 Arch / Debian / Ubuntu / Fedora（x86_64、aarch64）。保留已有的
Neovim 0.12+，否则安装官方版本到用户目录，命令放在 ~/.local/bin。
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
		--one-click) deps=1; yes=1 ;;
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
arch=$(uname -m)
[[ $arch != arm64 ]] || arch=aarch64
tool_dir=${XDG_DATA_HOME:-$HOME/.local/share}/nvim/tools
tool_bin=${XDG_BIN_HOME:-$HOME/.local/bin}
blue='' cyan='' green='' red='' gold='' reset='' dim=''
if [[ -t 1 && ${TERM:-dumb} != dumb && ! -v NO_COLOR ]]; then
	blue=$'\e[1;38;5;111m' cyan=$'\e[38;5;117m' green=$'\e[38;5;150m'
	red=$'\e[38;5;210m' gold=$'\e[38;5;222m' reset=$'\e[0m'
	dim=$'\e[38;5;242m'
fi
step() { printf '\n  %s%s / 04%s  %s%s%s\n' "$cyan" "$1" "$reset" "$blue" "$2" "$reset"; }
info() { printf '  %s│%s  %s\n' "$cyan" "$reset" "$*"; }
ok()   { printf '  %s✓%s  %s\n' "$green" "$reset" "$*"; }
warn() { printf '  %s!%s  %s\n' "$gold" "$reset" "$*" >&2; }
die()  { printf '  %s×%s  %s\n' "$red" "$reset" "$*" >&2; exit 1; }

# The bar measures completed tasks. Only curl reports byte percentages.
completed=0
frame=0
progress() {
	local title=$1 elapsed=${2:-0} width=24 filled pct bar rest
	local -a spin=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
	pct=$((100 * completed / total))
	if [[ ! $cyan ]]; then
		printf '  [%2d/%d] %3d%%  %s\n' "$completed" "$total" "$pct" "$title"
		return
	fi
	if (( ${COLUMNS:-80} < 70 )); then width=12; fi
	filled=$((width * completed / total))
	printf -v bar '%*s' "$filled" ''
	printf -v rest '%*s' "$((width - filled))" ''
	printf '\r\e[2K  %s%s%s%s%s %s%3d%%%s' "$cyan" "${bar// /━}" "$dim" "${rest// /─}" "$reset" "$green" "$pct" "$reset"
	if ((completed == total)); then
		printf '  %s✓  %s%s\n' "$green" "$title" "$reset"
	else
		printf '  %s%s%s  %s' "$gold" "${spin[frame%10]}" "$reset" "$title"
		if ((elapsed > 0 && ${COLUMNS:-80} >= 70)); then printf '  %s%ds%s' "$dim" "$elapsed" "$reset"; fi
	fi
}
clear_line() { if [[ $cyan ]]; then printf '\r\e[2K'; fi; }
finish() {
	clear_line
	completed=$((completed + 1))
	ok "$@"
}

# Read the foreground command's output without hiding sudo's password prompt.
# Keep full errors for diagnostics; never put arbitrary command output on the live line.
monitor() {
	local label=$1 title=$1 line rc started=$SECONDS frame=0
	while :; do
		if IFS= read -r -t 0.25 line; then
			case $line in
				'STARLIGHT> '*) title=${line#STARLIGHT> } ;;
				'Setting up '*|'installing '*|'upgrading '*|'['*'] Installing '*)
					[[ $line =~ (Setting\ up|installing|upgrading|Installing)\ ([a-zA-Z0-9_.+-]+) ]] || continue
					title=${BASH_REMATCH[2]:0:24} ;;
				*'%')
					[[ $line =~ ([0-9]+[.][0-9]+)%$ ]] || continue
					title="$label · ${BASH_REMATCH[1]}%" ;;
				*) continue ;;
			esac
		else
			rc=$?
			((rc > 128)) || break
		fi
		frame=$((frame + 1))
		progress "$title" "$((SECONDS - started))"
	done
}
run() {
	local label=$1
	shift
	progress "$label"
	if [[ $cyan ]]; then
		if "$@" 2>&1 | tee "$work/task.log" | monitor "$label"; then clear_line; return; fi
	else
		if "$@" >"$work/task.log" 2>&1; then return; fi
	fi
	clear_line
	tail -n 35 "$work/task.log" >&2
	die "$label 失败，未切换配置。"
}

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
tools=()
if ((bootstrap)); then
	[[ $arch == x86_64 || $arch == aarch64 ]] || die "不支持的架构：$arch"
	tools=(nvim tree-sitter node jdtls)
	if ((deps)); then tools+=(rg fd lazygit zoxide go java clice); fi
	info '组件  Neovim ≥ 0.12 · Lazy · Tree-sitter · Mason'
	info "工具  ${tools[*]}"
	info "命令  $tool_bin · 缺少或版本不足时下载并校验 SHA-256"
else
	info '组件  仅配置文件'
fi
if ((deps)); then
	case $distro in
		arch)
			packages=(base-devel git curl wget unzip tar gzip python python-pip python-pynvim diffutils xz)
			extras=(ripgrep fd go jdk21-openjdk lazygit zoxide wl-clipboard ttf-jetbrains-mono-nerd) ;;
		ubuntu|debian)
			packages=(git curl wget build-essential unzip tar gzip python3 python3-pip python3-venv python3-pynvim diffutils xz-utils)
			extras=(ripgrep fd-find golang-go openjdk-21-jdk-headless lazygit zoxide wl-clipboard fonts-jetbrains-mono) ;;
		fedora)
			packages=(git curl wget2 make gcc gcc-c++ unzip tar gzip python3 python3-pip python3-devel python3-neovim diffutils xz)
			extras=(ripgrep fd-find golang java-latest-openjdk-devel lazygit zoxide wl-clipboard jetbrains-mono-fonts-all) ;;
		*) die '--deps 仅支持 Arch / Debian / Ubuntu / Fedora。' ;;
	esac
	info "系统依赖  $distro · ${packages[*]} ${extras[*]}"
fi
# System packages, tools, plugin bootstrap and the final config switch.
total=$((deps + ${#tools[@]} + bootstrap + 1))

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

install_system() {
	local pkg
	local -a admin=()
	if ((EUID != 0)); then
		command -v sudo >/dev/null || die '安装系统依赖需要 sudo，已有基础环境可使用 --yes。'
		sudo -v
		admin=(sudo)
	fi
	case $distro in
		ubuntu|debian)
			run 'APT · 更新索引' "${admin[@]}" apt-get update -qq
			# Minimal images often have no apt lists before the update.
			for pkg in "${extras[@]}"; do
				if LC_ALL=C apt-cache policy "$pkg" | grep -E 'Candidate: [^ (]' >/dev/null; then
					packages+=("$pkg")
				else
					info "APT 无候选版本 · $pkg"
				fi
			done
			run 'APT · 安装依赖' "${admin[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${packages[@]}" ;;
		arch)
			# Avoid a partial upgrade on an existing rolling installation.
			if [[ ! -f /var/lib/pacman/sync/core.db ]]; then
				run 'Pacman · 初始化索引' "${admin[@]}" pacman -Sy --noconfirm
			fi
			for pkg in "${extras[@]}"; do
				if pacman -Si "$pkg" &>/dev/null; then packages+=("$pkg"); else info "Pacman 缺包 · $pkg"; fi
			done
			run 'Pacman · 安装依赖' "${admin[@]}" pacman -S --needed --noconfirm "${packages[@]}" ;;
		fedora)
			run 'DNF · 基础依赖' "${admin[@]}" dnf install -y --setopt=install_weak_deps=False "${packages[@]}"
			run 'DNF · 开发工具' "${admin[@]}" dnf install -y --setopt=install_weak_deps=False --skip-unavailable "${extras[@]}" ;;
	esac
	finish "系统依赖 · $distro"
}

fetch() {
	local -a opts=(-fL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 15 --max-time 600 -o "$2")
	if [[ $cyan ]]; then
		curl --progress-bar "${opts[@]}" "$1" 2>&1 | stdbuf -oL tr '\r' '\n'
	else
		curl -sS "${opts[@]}" "$1"
	fi
}

link_binary() {
	local src=$1 dest=$tool_bin/${1##*/}
	[[ -x $src ]] || die "缺少可执行文件：$src"
	if [[ -L $dest && $(readlink -- "$dest") == "$tool_dir/"* ]]; then
		ln -sfnT -- "$src" "$dest"
	elif [[ ! -e $dest && ! -L $dest ]]; then
		ln -s -- "$src" "$dest"
	elif [[ ! $dest -ef $src ]]; then
		die "拒绝覆盖非安装器管理的 $dest，请先移走它或设置 XDG_BIN_HOME。"
	fi
}

# Unpack next to the final directory, then publish the whole verified tree.
# Keep bundled runtimes (notably Neovim's share/ and clice's lib/) intact.
archive() {
	local dir=$tool_dir/$1 entry=$2 url=$3 sha=$4 root binary
	local -a children
	if [[ $arch == aarch64 ]]; then sha=${5:-$4}; fi
	if [[ ! -x $dir/$entry ]]; then
		run "下载 $1" fetch "$url" "$work/download"
		printf '%s  %s\n' "$sha" "$work/download" | sha256sum --check --status - || die "$1 SHA-256 校验失败，未安装。"
		unpack=$(mktemp -d -- "$tool_dir/.unpack.XXXXXXXX")
		root=$unpack
		if [[ $url == *.tar.* ]]; then
			tar -xf "$work/download" -C "$root" --no-same-owner
			if [[ ! -x $root/$entry ]]; then
				children=("$root"/*)
				((${#children[@]} == 1)) || die "$1 压缩包缺少 $entry"
				root=${children[0]}
			fi
		else
			gzip -dc -- "$work/download" >"$root/$entry"
			chmod +x "$root/$entry"
		fi
		[[ -x $root/$entry ]] || die "$1 缺少 $entry"
		mv -Tn -- "$root" "$dir"
		[[ -x $dir/$entry ]] || die "安装目录冲突：$dir"
		if [[ -d $unpack ]]; then rmdir -- "$unpack"; fi
		unpack=''
		rm -f -- "$work/download"
	fi
	case $entry in
		bin/jdtls) return ;;
		bin/node) for binary in node npm npx; do link_binary "$dir/bin/$binary"; done ;;
		bin/java) for binary in java javac; do link_binary "$dir/bin/$binary"; done ;;
		bin/go) for binary in go gofmt; do link_binary "$dir/bin/$binary"; done ;;
		*) link_binary "$dir/$entry" ;;
	esac
	hash -r
}

usable() {
	local name=$1 ver
	case $name in
		jdtls) [[ -x $JDTLS_HOME/bin/jdtls ]] ;;
		nvim) nvim --headless -u NONE -i NONE -n '+if !has("nvim-0.12") | cquit | endif' +qa ;;
		tree-sitter)
			ver=$(tree-sitter --version) && [[ $ver =~ ^tree-sitter\ ([0-9]+)\.([0-9]+) ]] &&
				((10#${BASH_REMATCH[1]} > 0 || 10#${BASH_REMATCH[2]} >= 26)) ;;
		node)
			node -e 'const [a,b,c]=process.versions.node.split(".").map(Number); process.exit(a>22 || a===22 && (b>22 || b===22 && c>=2) ? 0 : 1)' && npm --version ;;
		java)
			ver=$(java -version 2>&1) && [[ $ver =~ version\ \"([0-9]+) ]] && ((BASH_REMATCH[1] >= 21)) && command -v javac ;;
		go) go version ;;
		*) "$name" --version ;;
	esac
}

mkdir -p -- "$parent"
work=$(mktemp -d -- "$parent/.nvim-install.XXXXXXXX")
backup=''
unpack=''
cleanup() {
	local status=$?
	if [[ -n $backup && ! -e $target && ! -L $target && ( -e $backup || -L $backup ) ]]; then
		mv -Tn -- "$backup" "$target" || warn "请手动恢复 $backup"
	fi
	if [[ -n $unpack ]]; then rm -rf -- "$unpack"; fi
	rm -rf -- "$work"
	exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
step 02 '安装运行环境'
if ((deps)); then install_system; fi
if ((bootstrap)); then
	# shellcheck source=releases.sh
	source "$source_dir/scripts/releases.sh"
	mkdir -p -- "$tool_dir" "$tool_bin"
	original_path=$PATH
	export PATH="$tool_bin:$PATH" JDTLS_HOME="$tool_dir/jdtls-1.65.0"
	missing=()
	for tool in git curl unzip tar gzip xz sha256sum make cc python3; do
		command -v "$tool" >/dev/null || missing+=("$tool")
	done
	if ! command -v wget >/dev/null && ! command -v wget2 >/dev/null; then missing+=(wget); fi
	((${#missing[@]} == 0)) || die "缺少 ${missing[*]}。请使用 --one-click 安装系统依赖。"
	if command -v fdfind >/dev/null && ! command -v fd >/dev/null; then
		ln -s -- "$(command -v fdfind)" "$tool_bin/fd"
	fi
	for tool in "${tools[@]}"; do
		if [[ $cyan ]]; then progress "检查 $tool"; fi
		if usable "$tool" &>/dev/null; then
			origin='已就绪'
		else
			clear_line
			release "$tool" "$arch"
			usable "$tool" &>/dev/null || die "$tool 安装后不可用。"
			origin='官方发行包'
		fi
		if [[ $tool == nvim ]]; then
			version=$(nvim --version)
			finish "${version%%$'\n'*} · $origin"
		else
			finish "$tool · $origin"
		fi
	done
	if ((!deps)); then
		for tool in rg fd go java lazygit clice zoxide; do
			command -v "$tool" >/dev/null || warn "未找到 $tool，可用 --one-click 补齐。"
		done
	fi
fi

step 03 '准备插件与开发工具'
if ((bootstrap)); then
	# Stage an independent copy so a failed startup or a Lazy lockfile write
	# cannot replace the active config or modify the checkout.
	cp -a -- "$source_dir" "$work/nvim"
	info '按锁文件补齐插件，等待解析器与 Mason 安装完成…'
	info '首次安装可能需要几分钟，不会清理已有插件。'
	run 'Lazy · 插件与解析器' env -C "$work" XDG_CONFIG_HOME="$work" NVIM_APPNAME=nvim GIT_TERMINAL_PROMPT=0 \
		nvim --headless -n -i NONE --cmd 'let g:starlight_install = 1' \
		'+lua dofile(vim.fn.stdpath("config") .. "/scripts/bootstrap.lua")' '+qa!'
	summary=$(grep '^STARLIGHT: ' "$work/task.log") || { tail -n 35 "$work/task.log" >&2; die '未收到 Neovim 完成确认，未切换配置。'; }
	finish "${summary#STARLIGHT: }"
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
completed=$((completed + 1))
progress '配置就绪'
info "$target"
if ((bootstrap)) && [[ :$original_path: != *":$tool_bin:"* ]]; then
	printf "  %s!%s  请先执行：export PATH=%q:\"\$PATH\"\n" "$gold" "$reset" "$tool_bin"
fi
if [[ $target == "$(realpath -m -- "$config_home")/nvim" ]]; then
	printf '\n  %s启动  nvim%s    Space ?  快捷键    Space ff  搜索\n\n' "$green" "$reset"
else
	info '自定义目录已部署；默认 nvim 配置路径未切换。'
fi
