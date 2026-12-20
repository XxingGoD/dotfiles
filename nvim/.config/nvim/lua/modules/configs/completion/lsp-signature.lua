return function()
	require("modules.utils").load_plugin("lsp_signature", {
		bind = true,
		-- TODO: Remove the following line when nvim-cmp#1613 gets resolved
		check_completion_visible = false,
		floating_window = true,
		floating_window_above_cur_line = true,
		hi_parameter = "Search",
		hint_enable = true,
		-- ContentModified (-32801) is the server saying "your buffer moved
		-- before I answered, ask again": the reply is moot and the next
		-- keystroke re-asks. clice answers it whenever a didChange lands
		-- while a stateless signatureHelp builds its PCH, so without this
		-- every fast keystroke prints an RPC error.
		ignore_error = function(err, ctx)
			if err.code == -32801 then
				return true
			end
			local client = ctx and ctx.client_id and vim.lsp.get_client_by_id(ctx.client_id)
			return client ~= nil and vim.tbl_contains({ "clangd", "rust_analyzer" }, client.name)
		end,
		transparency = nil, -- disabled by default, allow floating win transparent value 1~100
		wrap = true,
		zindex = 45, -- avoid overlap with nvim.cmp
		handler_opts = { border = "single" },
	})
end
