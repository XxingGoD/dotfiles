return {
	before_init = function(params, config)
		if require("user.python").is_ctf(config.root_dir) then
			local settings = params.initializationOptions.settings
			settings.lint.ignore = { "F403", "F405" }
			settings.configuration = {
				lint = { ["per-file-ignores"] = { ["**/exp*.py"] = { "E731" }, ["**/*pwn*.py"] = { "E731" } } },
			}
		end
	end,
}
