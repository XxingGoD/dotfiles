# Neovim 快捷键手册

> 根据当前 `~/.config/nvim` 配置整理。
> 
> 主要来源：`lua/keymap/*.lua`、`lua/user/keymap/*.lua`，以及部分插件的 buffer-local 映射。

## 使用约定

- `<leader>`：空格键，即 `<Space>`。
- `<C-x>`：按住 Ctrl 再按 `x`。
- `<A-x>`：按住 Alt 再按 `x`。
- `<S-x>`：按住 Shift 再按 `x`。
- `N`：Normal 模式。
- `I`：Insert 模式。
- `V`：Visual 模式。
- `X`：Visual / Select 相关模式。
- `O`：Operator-pending 模式。
- `T`：Terminal 模式。
- LSP 相关快捷键只在当前 buffer 有 LSP 客户端附加时生效。
- Crates 相关快捷键只在对应 Rust/Cargo buffer 中生效。

## 快捷键帮助

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>` | N/I/X/S/O | WhichKey 自动显示当前可用的后续键位 |
| `<Space>?` | N | 显示 `<leader>` 快捷键帮助 |
| `:WhichKey n <leader>` | 命令行 | 手动查看 Normal 模式 Leader 映射 |
| `<C-p>` | N | 打开快捷键 / 命令面板 |

## 文件保存与退出

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-s>` | N/I | 保存当前文件 |
| `<C-q>` | N/I | 保存并退出 |
| `<A-S-q>` | N | 强制退出，不保存 |
| `<A-s>` | N | 使用 sudo 写入当前文件 |
| `<A-f>` | N | 切换保存时自动格式化 |
| `<A-S-f>` | N | 手动格式化当前 buffer |

当前保存时自动格式化默认关闭：

```lua
settings["format_on_save"] = false
```

相关命令：

```vim
:Format
:FormatToggle
:FormatterToggleFt {filetype}
```

格式化优先使用 Conform 外部工具，没有可用工具时才尝试允许的 LSP。用 `:ConformInfo` 查看当前文件的后端。
`:FormatToggle` 仅切换本次会话；`:FormatterToggleFt lua` 同时切换 Lua 手动和保存格式化。大文件跳过保存格式化，仍可手动执行。

## 基础编辑

### Normal 模式

| 快捷键 | 功能 |
| --- | --- |
| `j` / `k` | 上下移动，同时尽量保持原始列位置 |
| `<Up>` / `<Down>` | 上下移动，同时尽量保持原始列位置 |
| `<Space>+` / `<Space>-` | 数字递增 / 递减，也支持选区；原始 Ctrl 组合保留给 Codex |
| `Y` | 复制到行尾 |
| `D` | 删除到行尾 |
| `n` / `N` | 下一个 / 上一个搜索结果，并居中光标 |
| `J` | 合并下一行 |
| `<S-Tab>` | 切换当前代码折叠 |
| `<Esc>` | 清除搜索高亮；若 Flash 激活则关闭 Flash |
| `<Space>o` | 切换英文拼写检查 |

### Insert 模式

| 快捷键 | 功能 |
| --- | --- |
| `<C-u>` | 删除光标前一个插入块 |
| `<C-b>` | 向左移动一个字符 |
| `<C-a>` | 移动到当前行开头 |
| `<C-s>` | 保存文件 |
| `<C-q>` | 保存并退出 |
| `<Up>` / `<Down>` | 在插入模式中上下移动一行 |

### Command-line 模式

| 快捷键 | 功能 |
| --- | --- |
| `<C-b>` / `<C-f>` | 向左 / 向右移动 |
| `<C-a>` / `<C-e>` | 移到命令行开头 / 结尾 |
| `<C-d>` | 删除当前字符 |
| `<C-h>` | 退格 |
| `<C-t>` | 补全当前文件所在目录路径 |

### Visual 模式

| 快捷键 | 功能 |
| --- | --- |
| `J` / `K` | 将选中行向下 / 向上移动 |
| `<` / `>` | 减少 / 增加缩进，并保持选区 |

## 搜索与快速跳转

### Flash

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>w` | N/V | 跳转到单词 |
| `<Space>j` | N/V | 跳转到下方行 |
| `<Space>k` | N/V | 跳转到上方行 |
| `<Space>c` | N/V | 输入一个字符后快速跳转 |
| `<Space>C` | N/V | 输入两个字符后快速跳转 |

### 字符查找与结构移动

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `f{char}` | N/O/X | 向前查找字符 |
| `F{char}` | N/O/X | 向后查找字符 |
| `t{char}` | N/O/X | 查找字符并停在字符前 |
| `T{char}` | N/O/X | 查找字符并停在字符后 |
| `;` | N/O/X | 重复上一次结构移动 |
| `,` | N/O/X | 反向重复上一次结构移动 |

## 注释

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `gcc` | N | 注释 / 取消注释当前行 |
| `gbc` | N | 块注释 / 取消块注释当前行 |
| `gc{motion}` | N | 使用行注释操作符处理移动范围 |
| `gb{motion}` | N | 使用块注释操作符处理移动范围 |
| `gc` | V | 注释 / 取消注释选区 |
| `gb` | V | 块注释 / 取消块注释选区 |

示例：

```text
Vjjgc       注释当前行及下面两行
<C-v> ... gb 对矩形选区进行块注释
```

## Treesitter 结构操作

这些快捷键依赖对应语言的 Treesitter parser；大文件模式下 Treesitter 可能被关闭。

### 结构选择

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `af` | X/O | 选择整个函数 |
| `if` | X/O | 选择函数内部 |
| `ac` | X/O | 选择整个类 |
| `ic` | X/O | 选择类内部 |

示例：

```text
daf        删除整个函数
yif        复制函数内部
cic        替换类内部
```

### 函数和类移动

| 快捷键 | 功能 |
| --- | --- |
| `][` | 下一个函数开始 |
| `]]` | 下一个函数结尾 |
| `[[` | 上一个函数开始 |
| `[]` | 上一个函数结尾 |
| `]m` | 下一个类开始 |
| `]M` | 下一个类结尾 |
| `[m` | 上一个类开始 |
| `[M` | 上一个类结尾 |
| `;` | 重复上一次结构移动 |
| `,` | 反向重复上一次结构移动 |

### 参数操作

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>a` | N | 交换下一个参数 |
| `<Space>A` | N | 交换整个参数 |
| `om` | O | 跨语法树结构执行操作 |

## Leader 快捷键分组

### Buffer：`<Space>b`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>bn` | 新建 buffer |
| `<Space>bc` | 关闭当前 buffer |
| `<Space>be` | 按扩展名排序 buffer |

`<Space>bc` 来自用户覆盖层，`<Space>bd` 已被用户配置禁用。

### Debug：`<Space>d`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>db` | 设置条件断点 |
| `<Space>dc` | Run to cursor |
| `<Space>dl` | 运行上一次调试 |
| `<Space>do` | 打开调试 REPL |
| `<Space>dC` | 关闭调试 UI |

### Find：`<Space>f`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>ff` | 查找文件 |
| `<Space>fp` | 查找文本 / Pattern |
| `<Space>fs` | Visual 选区搜索 |
| `<Space>fg` | 查找 Git 对象 |
| `<Space>fd` | 查找 dossier |
| `<Space>fm` | 其他搜索 |
| `<Space>fr` | 恢复上次搜索 |
| `<Space>fR` | 恢复上次搜索 |
| `<Space>fc` | 打开 Telescope collections |

### Git：`<Space>g`

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>gG` | N | 打开 Fugitive |
| `<Space>gg` | N | 打开 / 关闭 lazygit；未安装时打开 Fugitive |
| `<Space>gd` | N | 打开 Diffview |
| `<Space>gD` | N | 关闭 Diffview |
| `gps` | N | Git push |
| `gpl` | N | Git pull |

### LSP：`<Space>l`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>ld` | 当前文件诊断 |
| `<Space>lw` | 工作区诊断 |
| `<Space>lp` | 项目诊断 |
| `<Space>lv` | 切换虚拟诊断行 |
| `<Space>lh` | 切换 inlay hints |
| `<Space>li` | 显示当前 buffer 的 LSP 信息 |
| `<Space>lr` | 重启当前 buffer 的 LSP |
| `<Space>ls` | 停止当前 buffer 的 LSP |
| `<Space>lS` | 启动当前 buffer 的 LSP |
| `<Space>lx` | 显示当前行诊断 |

### File Tree：`<Space>n`

| 快捷键 | 功能 |
| --- | --- |
| `<F3>` | 切换 NvimTree |
| `<C-n>` | 切换 Edgy 左侧布局 |
| `<Space>nt` | 切换 NvimTree |
| `<Space>nf` | 在 NvimTree 中定位当前文件 |
| `<Space>nr` | 刷新 NvimTree |

### Package：`<Space>p`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>ph` | 打开 Lazy |
| `<Space>ps` | Lazy sync |
| `<Space>pu` | Lazy update |
| `<Space>pi` | Lazy install |
| `<Space>pl` | Lazy log |
| `<Space>pc` | Lazy check |
| `<Space>pd` | Lazy debug |
| `<Space>pp` | Lazy profile |
| `<Space>pr` | Lazy restore |
| `<Space>px` | Lazy clean |

### Session / Symbols：`<Space>s`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>ss` | 保存 Session |
| `<Space>sl` | 加载当前 Session |
| `<Space>sd` | 删除当前 Session |
| `<Space>so` | 打开 / 关闭右侧符号大纲 |
| `<Space>st` | 查找当前文档符号 |
| `<Space>sw` | 查找工作区符号 |
| `<Space>sp` | 预览定义 |

### Search & Replace：`<Space>S`

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>Ss` | N | 打开搜索替换面板 |
| `<Space>Sp` | N | 使用当前单词进行项目搜索替换 |
| `<Space>Sp` | V | 使用选区进行项目搜索替换 |
| `<Space>Sf` | N | 在当前文件搜索替换 |

### Window：`<Space>W`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>Wc` | 关闭当前窗口 |
| `<Space>Wh` | 将窗口向左移动 |
| `<Space>Wj` | 将窗口向下移动 |
| `<Space>Wk` | 将窗口向上移动 |
| `<Space>Wl` | 将窗口向右移动 |

### Fold：`<Space>z`

| 快捷键 | 功能 |
| --- | --- |
| `<Space>zM` | 关闭所有折叠 |
| `<Space>zR` | 打开所有折叠 |
| `<Space>zj` | 跳到下一个折叠 |
| `<Space>zk` | 跳到上一个折叠 |
| `<Space>zm` | 关闭当前折叠 |
| `<Space>zr` | 打开当前折叠 |
| `<Space>zf` | 根据 motion 创建折叠 |
| `<Space>zd` | 删除当前折叠 |

## LSP 快捷键

以下映射为 buffer-local，只在 LSP 附加的 buffer 中生效。

| 快捷键 | 功能 |
| --- | --- |
| `K` | 显示悬浮文档 |
| `gd` | 预览定义 |
| `gD` | 跳转到定义 |
| `gh` | 查找引用 |
| `gm` | 查找实现 |
| `gs` | 显示签名帮助 |
| `ga` | 执行 Code Action |
| `grn` | 在当前文件范围重命名 |
| `<F2>` | 重命名符号 |
| `gR` | 在项目范围重命名 |
| `g[` / `g]` | 上一个 / 下一个诊断 |
| `gci` / `gco` | 查看传入 / 传出调用 |
| `go` | 打开 / 关闭符号大纲 |
| `gto` | 在 Telescope 中查看文档符号 |
| `<Space>so` | 打开 / 关闭右侧符号大纲 |
| `<Space>st` | 查找文档符号 |
| `<Space>sw` | 查找工作区符号 |
| `<Space>sp` | 预览定义 |
| `<Space>lx` | 显示当前行诊断 |
| `<Space>lv` | 切换虚拟诊断行 |
| `<Space>lh` | 切换 inlay hints |
| `<Space>li` | 查看当前 LSP 信息 |
| `<Space>lr` | 重启当前 LSP |
| `<Space>ls` | 停止当前 LSP |
| `<Space>lS` | 启动当前 LSP |

诊断列表：

| 快捷键 | 功能 |
| --- | --- |
| `gt` | 切换 Trouble 诊断列表 |
| `<Space>ld` | 当前文件诊断 |
| `<Space>lw` | 工作区诊断 |
| `<Space>lp` | 项目诊断 |

## GitSigns

以下快捷键只在启用 GitSigns 的 buffer 中生效。

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `]g` / `[g` | N | 下一个 / 上一个 hunk |
| `<Space>gs` | N | 暂存 / 取消暂存当前 hunk |
| `<Space>gs` | V | 暂存 / 取消暂存选中 hunk |
| `<Space>gr` | N/V | 重置当前 hunk |
| `<Space>gR` | N | 重置当前 buffer |
| `<Space>gp` | N | 预览当前 hunk |
| `<Space>gb` | N | 查看当前行 blame |
| `ih` | O/X | 选择当前 hunk |

## Buffer、Tab 和窗口

### Bufferline

| 快捷键 | 功能 |
| --- | --- |
| `<A-i>` / `<A-o>` | 切换到下一个 / 上一个 buffer |
| `<A-S-i>` / `<A-S-o>` | 将当前 buffer 向后 / 向前移动 |
| `<A-1>` … `<A-9>` | 跳转到第 1 … 9 个 buffer |
| `<Space>be` | 按扩展名排序 buffer |
| `<Space>bc` | 关闭当前 buffer |

### 窗口焦点和尺寸

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | N | 聚焦左 / 下 / 上 / 右窗口 |
| `<A-h>` / `<A-j>` / `<A-k>` / `<A-l>` | N | 向左 / 下 / 上 / 右调整窗口尺寸 |
| `<Space>Wh` / `<Space>Wj` / `<Space>Wk` / `<Space>Wl` | N | 将当前窗口向左 / 下 / 上 / 右交换 |
| `<Space>Wc` | N | 关闭当前窗口 |

Terminal 模式下也支持：

| 快捷键 | 功能 |
| --- | --- |
| `<C-w>h` / `<C-w>j` / `<C-w>k` / `<C-w>l` | 聚焦左 / 下 / 上 / 右窗口 |

### Tabpage

| 快捷键 | 功能 |
| --- | --- |
| `tn` | 新建 Tab |
| `tk` | 切换到下一个 Tab |
| `tj` | 切换到上一个 Tab |
| `to` | 仅保留当前 Tab |

## 终端

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-\\>` | N/I/T | 切换水平终端 |
| `<A-\\>` | N/I/T | 切换垂直终端 |
| `<F5>` | N/I/T | 切换垂直终端 |
| `<A-d>` | N/I/T | 切换浮动终端 |
| `<Esc><Esc>` | T | 从 Terminal 模式返回 Normal 模式 |

## 调试 DAP

| 快捷键 | 功能 |
| --- | --- |
| `<F6>` | Run / Continue |
| `<F7>` | Stop |
| `<F8>` | 切换断点 |
| `<F9>` | Step into |
| `<F10>` | Step out |
| `<F11>` | Step over |
| `<Space>db` | 设置条件断点 |
| `<Space>dc` | Run to cursor |
| `<Space>dl` | 运行上一次调试 |
| `<Space>do` | 打开调试 REPL |
| `<Space>dC` | 关闭调试 UI |
| `K` | 调试期间计算光标下表达式 |

## 补全与 Snippet

以下映射主要在 Insert / Select 模式生效。

| 快捷键 | 功能 |
| --- | --- |
| `<C-p>` | 选择上一个补全项 |
| `<C-n>` | 选择下一个补全项 |
| `<C-d>` / `<C-f>` | 补全文档向上 / 向下滚动 |
| `<C-w>` | 关闭补全菜单 |
| `<Tab>` | 选择下一个补全项；无菜单时展开或跳转 Snippet |
| `<S-Tab>` | 选择上一个补全项；无菜单时反向跳转 Snippet |
| `<CR>` | 确认当前补全项 |

## 文件树

### NvimTree

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<F3>` | N | 切换 NvimTree |
| `<Space>nt` | N | 切换 NvimTree |
| `<Space>nf` | N | 定位当前文件 |
| `<Space>nr` | N | 刷新 NvimTree |
| `<F2>` | NvimTree buffer | 重命名当前文件 |

### Dashboard

| 快捷键 | 功能 |
| --- | --- |
| `<Space>ad` | 返回 Alpha Dashboard |

## SnipRun

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>r` | N | 运行当前文件 |
| `<Space>r` | V | 运行当前选区 |

## Rust Crates

以下快捷键只在 Crates 支持的 Rust/Cargo buffer 中生效。

| 快捷键 | 功能 |
| --- | --- |
| `<Space>ct` | 切换 crate spec 活动信息 |
| `<Space>cr` | 重新加载 crate spec |
| `<Space>cs` | 打开 / 关闭 crate 信息弹窗 |
| `<Space>cv` | 选择版本 |
| `<Space>cf` | 选择 features |
| `<Space>cd` | 查看项目依赖 |
| `<Space>cu` | 更新当前 crate spec |
| `<Space>cu` | V 模式：更新选中 crates spec |
| `<Space>ca` | 更新全部 crates spec |
| `<Space>cU` | 升级当前 crate |
| `<Space>cU` | V 模式：升级选中 crates |
| `<Space>cA` | 升级全部 crates |
| `<Space>cH` | 打开当前 crate 首页 |
| `<Space>cR` | 打开当前 crate 仓库 |
| `<Space>cD` | 打开当前 crate 文档 |
| `<Space>cC` | 打开 crates.io 页面 |

## Markdown

| 快捷键 | 功能 |
| --- | --- |
| `<F1>` | 切换 Markdown 预览 |
| `<F12>` | 预览 Markdown |

## Codex

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-a>` | N | 打开 Codex 输入；空输入时直接打开终端 |
| `<C-a>` | V | 将选区发送给 Codex |
| `<C-x>` | N | 将当前文件路径发送给 Codex |
| `<C-x>` | V | 将选区作为引用发送给 Codex |
| `<C-.>` | N | 切换 Codex 面板 |

## Fold 快速参考

| 快捷键 | 功能 |
| --- | --- |
| `<Space>zM` | 关闭所有折叠 |
| `<Space>zR` | 打开所有折叠 |
| `<Space>zj` / `<Space>zk` | 跳到下一个 / 上一个折叠 |
| `<Space>zm` / `<Space>zr` | 关闭 / 打开当前折叠 |
| `<Space>zf` | 创建折叠 |
| `<Space>zd` | 删除当前折叠 |
| `<S-Tab>` | 切换当前折叠 |

## 用户覆盖与冲突说明

用户配置层位于 `lua/user/keymap/`：

- `<Space>ad` 增加返回 Dashboard。
- `<Space>bc` 明确绑定为 `:bdelete`。
- `<Space>Wc` 绑定为关闭当前窗口。
- `<Space>bd` 被禁用。
- 全局 `bc` 被禁用。
- `K` 在普通 LSP buffer 中显示文档，在调试会话中被 DAP 临时改为计算表达式。
- `<F2>` 在普通 LSP buffer 中重命名，在 NvimTree buffer 中重命名文件。
- `<C-p>` 在 Normal 模式打开快捷键命令面板，在 Insert 模式用于选择上一个补全项。

## 大文件模式注意事项

大文件模式会关闭部分高负载功能，可能影响以下快捷键：

- Treesitter textobject：`af`、`if`、`ac`、`ic`。
- Treesitter 结构移动：`][`、`]]`、`[[`、`[]`、`]m`、`]M`、`[m`、`[M`。
- GitSigns hunk 映射。
- nvim-cmp 补全。默认只有 Python 大文件保留语言服务和诊断，C/C++ 大文件不启动 clice。
- 用 `:BigFileInfo` 检查触发原因和文件大小。
- inlay hints。

大文件模式阈值来自 `lua/core/settings.lua`：

```text
文件大小 >= 2 MiB
行数 >= 20,000
文件大小 >= 96 KiB 且行数 >= 3,000
```

> 本文档重点列出配置中显式声明的快捷键；插件自身的默认映射（例如 NvimTree、cmp 的未覆盖默认行为）未全部展开。
