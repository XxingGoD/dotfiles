-- Neovim 0.13's markdown.vim and markdown.lua both undo the normal-mode
-- heading mappings. Keep the Lua cleanup and the Vimscript visual mappings.
local undo = vim.b.undo_ftplugin
if undo and undo:find('exe "nunmap <buffer> ]]"', 1, true) and undo:find('exe "nunmap <buffer> [["', 1, true) then
	vim.b.undo_ftplugin = undo:gsub(vim.pesc("|sil! nunmap <buffer> [[|sil! nunmap <buffer> ]]"), "")
end
