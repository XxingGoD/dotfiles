#!/usr/bin/env bash
set -euo pipefail

usage() {
	cat <<'EOF'
Starlight / Neovim · Linux 安装器
用法：bash scripts/install.sh [选项]

  --dry-run       仅预览，不写文件、不联网
  -y, --yes       按计划执行，适合无人值守安装
  --deps          同时用 pacman 安装 Arch Linux 依赖（需要 sudo）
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
packages=(neovim git base-devel curl unzip tar gzip ripgrep fd nodejs npm python python-pip python-pynvim tree-sitter-cli go jdk21-openjdk lazygit zoxide wl-clipboard ttf-jetbrains-mono-nerd)
if ((deps)); then
	command -v pacman >/dev/null || die '--deps 仅支持 Arch Linux。'
	info "pacman --needed  ${packages[*]}"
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
	args=(-S --needed)
	if ((yes)); then args+=(--noconfirm); fi
	sudo pacman "${args[@]}" "${packages[@]}"
fi
if ((bootstrap)); then
	missing=()
	for tool in nvim git curl unzip tar gzip make cc node npm python3; do
		command -v "$tool" >/dev/null || missing+=("$tool")
	done
	((${#missing[@]} == 0)) || die "缺少 ${missing[*]}。Arch 可加 --deps，或用 --no-bootstrap 仅部署配置。"
	version=$(nvim --version)
	if [[ ! $version =~ ^NVIM\ v([0-9]+)\.([0-9]+) ]] || ((BASH_REMATCH[1] == 0 && BASH_REMATCH[2] < 12)); then
		die '需要 Neovim 0.12 或更高版本。'
	fi
	ok "${version%%$'\n'*}"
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
	if ! (cd "$work" && XDG_CONFIG_HOME="$work" NVIM_APPNAME=nvim GIT_TERMINAL_PROMPT=0 \
		nvim --headless -n -i NONE --cmd 'let g:starlight_install = 1' \
		'+lua dofile(vim.fn.stdpath("config") .. "/scripts/bootstrap.lua")' '+qa!') >"$work/bootstrap.log" 2>&1; then
		cat "$work/bootstrap.log" >&2
		die '组件安装失败，未切换配置。修复上方错误后可重新运行。'
	fi
	grep '^STARLIGHT: ' "$work/bootstrap.log" | sed 's/^STARLIGHT: /     /' || die '未收到 Neovim 完成确认，未切换配置。'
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
