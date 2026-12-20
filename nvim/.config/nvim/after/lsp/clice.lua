-- Official clice config for Neovim 0.11 and newer, placed in `after/lsp/` so it
-- overrides the copy shipped by nvim-lspconfig (same config name).
local home = vim.fs.normalize(vim.env.HOME or "~")

-- Search by directory, not by marker type. Never use the home Git repository.
local root_markers = { "clice.toml", "compile_commands.json", ".clang-tidy", ".clang-format", "compile_flags.txt", "configure.ac", ".git" }

return {
	filetypes = { "c", "cpp" },

	root_dir = function(bufnr, on_dir)
		if not require("core.bigfile").lsp_allowed(bufnr) then
			return
		end

		local name = vim.api.nvim_buf_get_name(bufnr)
		if name == "" then
			return
		end

		local dir = vim.fs.dirname(name)
		local root = vim.fs.root(dir, { root_markers })
		if root and root ~= home then
			return on_dir(root)
		end
		if dir ~= home then
			on_dir(dir)
		end
	end,

	capabilities = {
		textDocument = {
			completion = {
				editsNearCursor = true,
			},
		},
		offsetEncoding = { "utf-8" },
	},

	-- 1.0 has no --log-level flag; the same setting comes from the environment.
	cmd = { "clice", "serve" },
	cmd_env = { CLICE_LOG_LEVEL = "warn" },
}
