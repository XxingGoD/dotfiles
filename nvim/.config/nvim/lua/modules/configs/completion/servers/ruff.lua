-- https://github.com/neovim/nvim-lspconfig/blob/master/lsp/ruff.lua
return {
	cmd = { "ruff", "server" },
	filetypes = { "python" },
	root_dir = function(bufnr, on_dir)
		local root = vim.fs.root(bufnr, { { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git", ".venv" } })
		local home = vim.uv.os_homedir()
		if not root or root == home then
			root = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
		end
		if root and root ~= home then
			on_dir(root)
		end
	end,
	init_options = {
		settings = {
			lint = {
				select = {
					-- enable: pycodestyle
					"E",
					-- enable: pyflakes
					"F",
				},
				extendSelect = {
					-- enable: isort
					"I",
				},
			},
			-- the same line length as black
			lineLength = 88,
			configurationPreference = "filesystemFirst",
		},
	},
}
