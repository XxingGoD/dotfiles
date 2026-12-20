return function()
	local settings = require("core.settings")
	local blocked = settings.formatter_block_list
	local disabled_dirs = vim.tbl_map(function(path)
		return vim.regex(vim.fs.normalize(path))
	end, settings.format_disabled_dirs)

	local function format(buf, automatic)
		local ft = vim.bo[buf].filetype
		if automatic and (vim.bo[buf].buftype ~= "" or require("core.bigfile").is_big(buf)) then
			return
		end
		local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf)) or ""
		local disabled = blocked[ft]
		for _, pattern in ipairs(disabled_dirs) do
			if pattern:match_str(dir) then
				disabled = true
				break
			end
		end
		if disabled then
			if not automatic then
				vim.notify("Formatting disabled for this file", vim.log.levels.WARN)
			end
			return
		end

		local failure
		local attempted = require("conform").format({
			bufnr = buf,
			timeout_ms = settings.format_timeout,
			lsp_format = "fallback",
			filter = function(client)
				return not settings.server_formatting_block_list[client.name]
			end,
			quiet = true,
		}, function(err, changed)
			if err then
				failure = err
			elseif changed and settings.format_notify then
				vim.notify("Formatted " .. ft)
			end
		end)
		if attempted and failure then
			vim.notify(failure, vim.log.levels.ERROR, { title = "Format" })
		elseif not attempted and not automatic then
			vim.notify("No formatter available for " .. ft .. "; see :ConformInfo", vim.log.levels.WARN)
		end
	end

	local group = vim.api.nvim_create_augroup("format_on_save", { clear = true })
	local function configure()
		vim.api.nvim_clear_autocmds({ group = group })
		if settings.format_on_save then
			vim.api.nvim_create_autocmd("BufWritePre", {
				group = group,
				callback = function(event)
					format(event.buf, true)
				end,
			})
		end
	end
	configure()
	vim.api.nvim_create_user_command("Format", function()
		format(vim.api.nvim_get_current_buf(), false)
	end, {})
	vim.api.nvim_create_user_command("FormatToggle", function()
		settings.format_on_save = not settings.format_on_save
		configure()
		vim.notify("Format on save: " .. (settings.format_on_save and "on" or "off"))
	end, {})
	vim.api.nvim_create_user_command("FormatterToggleFt", function(opts)
		local ft = opts.args
		blocked[ft] = not blocked[ft]
		vim.notify("Formatting " .. ft .. ": " .. (blocked[ft] and "off" or "on"))
	end, { nargs = 1, complete = "filetype" })
end
