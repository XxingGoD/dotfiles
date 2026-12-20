local definitions = {
	indent = {
		{ "FileType,BufWinEnter", "*", "setlocal noautoindent nosmartindent nocopyindent nopreserveindent nocindent indentexpr=" },
	},
	neovide = {
		{ "VimEnter,ColorScheme", "*", "lua require('user.neovide').apply()" },
	},
}

return definitions
