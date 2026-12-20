local python = require("user.python")

return {
	before_init = function(_, config)
		local root = config.root_dir
		local settings = config.settings
		local path = python.resolve(root)
		if path then
			settings.python = settings.python or {}
			settings.python.pythonPath = settings.python.pythonPath or path
		end
		if python.is_ctf(root) then
			local analysis = settings.basedpyright.analysis
			analysis.diagnosticSeverityOverrides = {
				reportAssignmentType = "none",
				reportWildcardImportFromLibrary = "none",
			}
			local source = vim.fs.joinpath(vim.uv.os_homedir(), "CtfTools", "pwncli")
			if vim.fn.isdirectory(source) == 1 then
				analysis.extraPaths = analysis.extraPaths or {}
				table.insert(analysis.extraPaths, source)
			end
		end
	end,
}
