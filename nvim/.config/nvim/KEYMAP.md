# Neovim 快捷键手册

当前配置的 Leader 键是空格：

```text
<leader> = <Space>
```

## 快捷键帮助

```text
<Space>       显示当前可用的后续快捷键（WhichKey）
<Space>?      打开完整的 Leader 快捷键帮助
:WhichKey n <leader>
```

## 基础移动

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `h` / `l` | Normal | 左移 / 右移 |
| `j` / `k` | Normal | 下移 / 上移，并尽量保持原始列位置 |
| `w` | Normal | 下一个单词开头 |
| `b` | Normal | 上一个单词开头 |
| `e` | Normal | 当前或下一个单词结尾 |
| `0` | Normal | 行首 |
| `^` | Normal | 行首第一个非空字符 |
| `$` | Normal | 行尾 |
| `gg` | Normal | 文件开头 |
| `G` | Normal | 文件结尾 |
| `{` / `}` | Normal | 上一个 / 下一个段落或空行 |
| `%` | Normal | 在配对括号或结构之间跳转 |

## 字符查找

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `f{char}` | Normal / Operator / Visual | 向右查找字符并停在字符上 |
| `F{char}` | Normal / Operator / Visual | 向左查找字符并停在字符上 |
| `t{char}` | Normal / Operator / Visual | 向右查找字符并停在字符前 |
| `T{char}` | Normal / Operator / Visual | 向左查找字符并停在字符后 |
| `;` | Normal / Operator / Visual | 重复上一次字符或结构移动 |
| `,` | Normal / Operator / Visual | 反向重复上一次字符或结构移动 |

## Flash 快速跳转

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>w` | Normal / Visual | 跳转到单词 |
| `<Space>j` | Normal / Visual | 跳到下方行 |
| `<Space>k` | Normal / Visual | 跳到上方行 |
| `<Space>c` | Normal / Visual | 按一个字符跳转 |
| `<Space>C` | Normal / Visual | 按两个字符跳转 |

## 搜索

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `/pattern` | Normal | 向下搜索 |
| `?pattern` | Normal | 向上搜索 |
| `n` | Normal | 下一个搜索结果，并居中显示 |
| `N` | Normal | 上一个搜索结果，并居中显示 |
| `<Esc>` | Normal | 清除搜索高亮 |

## 插入模式

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-b>` | Insert | 左移一个字符 |
| `<C-a>` | Insert | 移到当前行开头 |
| `<Up>` / `<Down>` | Insert | 上移 / 下移一行 |
| `<C-u>` | Insert | 删除光标前一个插入块 |
| `<C-s>` | Insert | 保存文件 |
| `<C-q>` | Insert | 保存并退出 |

## 保存和退出

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-s>` | Normal | 保存文件 |
| `<C-q>` | Normal | 保存并退出 |
| `<A-S-q>` | Normal | 强制退出，不保存 |
| `<A-s>` | Normal | 使用 sudo 写入当前文件 |
| `<A-f>` | Normal | 切换保存时自动格式化 |
| `<A-S-f>` | Normal | 手动格式化当前 buffer |

格式化命令：

```vim
:Format
:FormatToggle
:FormatterToggleFt {filetype}
```

当前默认关闭保存时自动格式化：

```lua
settings["format_on_save"] = false
```

## Visual 行编辑

先使用 `V` 进入 Visual Line 模式，再选择多行：

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `J` | Visual | 将选中行向下移动 |
| `K` | Visual | 将选中行向上移动 |
| `<` | Visual | 减少缩进并保持选区 |
| `>` | Visual | 增加缩进并保持选区 |

示例：

```text
Vjj>       选中当前行及下面两行并增加缩进
VjjJ       将选中的行向下移动
```

## 块编辑（Visual Block）

使用：

```text
<C-v>
```

进入 Visual Block 模式，然后使用 `h`、`j`、`k`、`l` 扩展矩形选区。

| 操作 | 步骤 | 功能 |
| --- | --- | --- |
| 块删除 | `<C-v>` → 选择区域 → `d` | 删除矩形区域 |
| 块复制 | `<C-v>` → 选择区域 → `y` | 复制矩形区域 |
| 块粘贴 | 移动到目标位置 → `p` | 粘贴矩形区域 |
| 块替换 | `<C-v>` → 选择区域 → `c` → 输入 → `<Esc>` | 替换矩形区域 |
| 多行前插入 | `<C-v>` → 选择多行 → `I` → 输入 → `<Esc>` | 多行开头插入内容 |
| 多行末尾追加 | `<C-v>` → 选择多行 → `A` → 输入 → `<Esc>` | 多行末尾追加内容 |
| 增加缩进 | Visual 选区 → `>` | 增加缩进 |
| 减少缩进 | Visual 选区 → `<` | 减少缩进 |

示例：给多行添加 `//`：

```text
<C-v>
选择多行第一列
I
//
<Esc>
```

原文：

```c
foo();
bar();
baz();
```

结果：

```c
//foo();
//bar();
//baz();
```

示例：给多行末尾添加分号：

```text
<C-v>
选择多行末尾
A
;
<Esc>
```

## 注释

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `gcc` | Normal | 注释 / 取消注释当前行 |
| `gbc` | Normal | 块注释 / 取消块注释 |
| `gc{motion}` | Normal | 使用操作符注释移动范围 |
| `gb{motion}` | Normal | 使用操作符块注释移动范围 |
| `gc` | Visual | 注释选中行 |
| `gb` | Visual | 块注释选区 |

示例：

```text
Vjjgc       注释当前行及下面两行
<C-v> ... gb 对矩形选区进行块注释
```

## Treesitter 结构选择和移动

这些快捷键需要对应语言的 Treesitter parser。大文件模式中 Treesitter 会关闭，因此这些功能在大文件中不可用。

### 选择代码结构

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `af` | Visual / Operator | 选择整个函数 |
| `if` | Visual / Operator | 选择函数内部 |
| `ac` | Visual / Operator | 选择整个类 |
| `ic` | Visual / Operator | 选择类内部 |

示例：

```text
daf        删除整个函数
yif        复制函数内部
cic        替换类内部
```

### 函数和类移动

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `][` | Normal / Operator / Visual | 下一个函数开始 |
| `]]` | Normal / Operator / Visual | 下一个函数结尾 |
| `[[` | Normal / Operator / Visual | 上一个函数开始 |
| `[]` | Normal / Operator / Visual | 上一个函数结尾 |
| `]m` | Normal / Operator / Visual | 下一个类开始 |
| `]M` | Normal / Operator / Visual | 下一个类结尾 |
| `[m` | Normal / Operator / Visual | 上一个类开始 |
| `[M` | Normal / Operator / Visual | 上一个类结尾 |
| `;` | Normal / Operator / Visual | 重复结构移动 |
| `,` | Normal / Operator / Visual | 反向重复结构移动 |

### 参数操作

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<Space>a` | Normal | 交换下一个参数 |
| `<Space>A` | Normal | 交换整个参数 |
| `om` | Operator | 跨语法树结构操作 |

## Leader 分组

### Buffer：`<Space>b`

```text
<Space>bc       关闭当前 buffer
<Space>bn       新建 buffer
<Space>be       按扩展名排序 buffer
```

### Debug：`<Space>d`

```text
<Space>db       设置条件断点
<Space>dc       Run to cursor
<Space>dl       运行上一次调试
<Space>do       打开调试 REPL
<Space>dC       关闭调试 UI
```

### Find：`<Space>f`

```text
<Space>ff       查找文件
<Space>fp       查找文本
<Space>fg       查找 Git 对象
<Space>fd       查找 dossier
<Space>fm       其他搜索
<Space>fr       恢复上次搜索
<Space>fR       恢复上次搜索
<Space>fc       打开 Telescope collections
```

### Git：`<Space>g`

```text
<Space>gG       打开 Fugitive
<Space>gg       打开或关闭 lazygit
<Space>gd       打开 Diffview
<Space>gD       关闭 Diffview
gps            Git push
gpl            Git pull
```

### LSP：`<Space>l`

```text
<Space>ld       当前文件诊断
<Space>lw       工作区诊断
<Space>lp       项目诊断
<Space>lv       切换虚拟诊断行
<Space>lh       切换 inlay hints
```

其他常用 LSP 快捷键：

```text
gd             跳转定义
gh             查找引用
gm             查找实现
gs             显示签名帮助
grn            重命名符号
<F2>           重命名符号
gto            文档符号
<Space>st      文档符号
<Space>sw      工作区符号
```

### File Tree：`<Space>n`

```text
<F3>           切换 NvimTree
<C-n>          切换文件树布局
<Space>nt      切换 NvimTree
<Space>nf      定位当前文件
<Space>nr      刷新 NvimTree
```

### Package：`<Space>p`

```text
<Space>ph       打开 Lazy
<Space>ps       Lazy sync
<Space>pu       Lazy update
<Space>pi       Lazy install
<Space>pl       Lazy log
<Space>pc       Lazy check
<Space>pd       Lazy debug
<Space>pp       Lazy profile
<Space>pr       Lazy restore
<Space>px       Lazy clean
```

### Session / Symbols：`<Space>s`

```text
<Space>ss       保存 Session
<Space>sl       加载当前 Session
<Space>sd       删除当前 Session
<Space>st       文档符号
<Space>sw       工作区符号
```

### Search & Replace：`<Space>S`

```text
<Space>Ss       打开搜索替换面板
<Space>Sp       替换当前单词（项目）
<Space>Sf       替换当前单词（当前文件）
```

Visual 模式：

```text
<Space>Sp       使用选区进行项目搜索替换
```

### Window：`<Space>W`

```text
<Space>Wc       关闭窗口
<Space>Wh       向左移动窗口
<Space>Wj       向下移动窗口
<Space>Wk       向上移动窗口
<Space>Wl       向右移动窗口
```

### Fold：`<Space>z`

```text
<Space>zM       关闭所有折叠
<Space>zR       打开所有折叠
<Space>zj       下一个折叠
<Space>zk       上一个折叠
<Space>zm       关闭当前折叠
<Space>zr       打开当前折叠
<Space>zf       创建折叠
<Space>zd       删除当前折叠
<Space><Tab>    切换当前折叠
```

## 终端

| 快捷键 | 模式 | 功能 |
| --- | --- | --- |
| `<C-\\>` | Normal / Insert / Terminal | 水平 ToggleTerm |
| `<A-\\>` | Normal / Insert / Terminal | 垂直 ToggleTerm |
| `<F5>` | Normal / Insert / Terminal | 垂直 ToggleTerm |
| `<A-d>` | Normal / Insert / Terminal | 浮动 ToggleTerm |
| `<Esc><Esc>` | Terminal | 返回 Normal 模式 |

## 文件树和窗口

```text
<F3>           Toggle NvimTree
<C-n>          Toggle Edgy 左侧布局
<Space>nt      Toggle NvimTree
<Space>nf      查找当前文件
<Space>nr      刷新文件树
```

## 大文件模式

当前大文件阈值：

```text
文件大小 >= 2 MiB
行数 >= 20,000
文件大小 >= 128 KiB 且行数 >= 5,000
```

大文件模式会关闭：

- Treesitter 语法分析和结构折叠
- Git signs
- cmp buffer 补全
- inlay hints
- 部分高负载 UI 功能

C、C++ 和 Python 大文件仍允许 LSP 连接：

```text
C/C++：Clice
Python：basedpyright / Ruff
```

因此大 C/C++ 文件仍可使用跳转、引用、诊断和 LSP 操作，但 `af`、`if`、`ac`、`ic` 等 Treesitter textobject 快捷键不可用。
