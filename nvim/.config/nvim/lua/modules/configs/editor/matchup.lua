return function()
	-- The built-in Lua plugin is disabled; vim-matchup still clears its legacy augroup.
	vim.api.nvim_create_augroup("matchparen", { clear = false })
	vim.g.matchup_transmute_enabled = 1
	vim.g.matchup_surround_enabled = 1
	vim.g.matchup_matchparen_offscreen = { method = "popup" }
end
