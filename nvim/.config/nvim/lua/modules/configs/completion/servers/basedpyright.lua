local markers = { "pyrightconfig.json", "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", ".venv", "venv" }

return {
	root_dir = function(bufnr, on_dir)
		local name = vim.api.nvim_buf_get_name(bufnr)
		if name == "" then
			return
		end
		local dir = vim.fs.dirname(name)
		local root = vim.fs.root(dir, { markers })
		local home = vim.uv.os_homedir()
		if not root or root == home then
			root = dir
		end
		if root ~= home then
			on_dir(root)
		end
	end,
	settings = {
		basedpyright = {
			disableOrganizeImports = true,
			analysis = {
				autoSearchPaths = true,
				diagnosticMode = "openFilesOnly",
				typeCheckingMode = "standard",
				exclude = { "**/.venv", "**/venv", "**/env", "**/__pycache__", "**/site-packages", "**/dist-packages" },
			},
		},
	},
}
