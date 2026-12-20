local root = vim.fs.joinpath(vim.fn.stdpath("data"), "tools", "jdtls-1.65.0")
local launcher = vim.fs.joinpath(root, "bin", "jdtls")

if vim.fn.isdirectory(root) == 1 then
	return {
		cmd = {
			launcher,
			"-data",
			vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "workspace"),
		},
	}
end

return {}
