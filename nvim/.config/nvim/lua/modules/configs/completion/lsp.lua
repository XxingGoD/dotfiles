return function()
	require("completion.formatting")()

	require("completion.neoconf").setup()
	require("completion.mason").setup()
	require("completion.mason-lspconfig").setup()

	local opts = {
		capabilities = require("cmp_nvim_lsp").default_capabilities(vim.lsp.protocol.make_client_capabilities()),
	}
	if vim.fn.executable("dart") == 1 then
		require("modules.utils").register_server("dartls", opts)
	end

	require("user.configs.lsp")

	-- C/C++: clice. Server settings live in `after/lsp/clice.lua`; only fill in client capabilities.
	require("modules.utils").register_server("clice", opts)
end
