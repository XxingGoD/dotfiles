local M = {}

M.setup = function()
	local lsp_deps = require("core.settings").lsp_deps
	local mason_registry = require("mason-registry")
	local mason_lspconfig = require("mason-lspconfig")
	local managed = {}
	for _, name in ipairs(lsp_deps) do
		managed[name] = true
	end

	local local_jdtls = vim.fn.executable(vim.fs.joinpath(vim.fn.stdpath("data"), "tools", "jdtls-1.65.0", "bin", "jdtls")) == 1
	-- The installer owns the queue during bootstrap; don't fetch a second copy of the local JDT LS.
	require("modules.utils").load_plugin("mason-lspconfig", {
		ensure_installed = vim.g.starlight_install and {} or vim.tbl_filter(function(name)
			return name ~= "jdtls" or not local_jdtls
		end, lsp_deps),
		-- Skip auto enable because we are loading language servers lazily
		automatic_enable = false,
	})

	vim.diagnostic.config({
		signs = true,
		underline = true,
		virtual_text = false,
		update_in_insert = false,
	})

	local opts = {
		capabilities = vim.tbl_deep_extend(
			"force",
			vim.lsp.protocol.make_client_capabilities(),
			require("cmp_nvim_lsp").default_capabilities()
		),
	}

	local function with_bigfile_guard(lsp_name, config)
		local inherited = vim.lsp.config[lsp_name] or {}
		local root_dir = config.root_dir or inherited.root_dir
		local root_markers = config.root_markers or inherited.root_markers

		config.root_dir = function(bufnr, on_dir)
			if not require("core.bigfile").lsp_allowed(bufnr) then
				return
			end

			if type(root_dir) == "function" then
				root_dir(bufnr, on_dir)
			elseif type(root_dir) == "string" then
				on_dir(root_dir)
			else
				on_dir(root_markers and vim.fs.root(bufnr, root_markers) or nil)
			end
		end

		return config
	end

	---A handler to setup all servers defined under `completion/servers/*.lua`
	---@param lsp_name string
	local function mason_lsp_handler(lsp_name)
		-- Installing another Mason package must not activate a second C/C++ or Rust server.
		if not managed[lsp_name] or lsp_name == "clangd" or lsp_name == "mcppls" or lsp_name == "rust_analyzer" then
			return
		end

		local ok, custom_handler = pcall(require, "user.configs.lsp-servers." .. lsp_name)
		local default_ok, default_handler = pcall(require, "completion.servers." .. lsp_name)
		-- Use preset if there is no user definition
		if not ok then
			ok, custom_handler = default_ok, default_handler
		end

		if not ok then
			-- Default to use factory config for server(s) that doesn't include a spec
			require("modules.utils").register_server(lsp_name, with_bigfile_guard(lsp_name, vim.deepcopy(opts)))
		elseif type(custom_handler) == "function" then
			-- Case where language server requires its own setup
			-- Be sure to call `vim.lsp.config()` within the setup function.
			-- Refer to |vim.lsp.config()| for documentation.
			custom_handler(opts)
			vim.lsp.config(lsp_name, with_bigfile_guard(lsp_name, {}))
			vim.lsp.enable(lsp_name)
		elseif type(custom_handler) == "table" then
			local config = vim.tbl_deep_extend(
				"force",
				opts,
				type(default_handler) == "table" and default_handler or {},
				custom_handler
			)
			require("modules.utils").register_server(lsp_name, with_bigfile_guard(lsp_name, config))
		else
			vim.notify(
				string.format(
					"Failed to setup [%s].\n\nServer definition under `completion/servers` must return\neither a fun(opts) or a table (got '%s' instead)",
					lsp_name,
					type(custom_handler)
				),
				vim.log.levels.ERROR,
				{ title = "nvim-lspconfig" }
			)
		end
	end

	---A simplified mimic of <mason-lspconfig 1.x>'s `setup_handlers` callback.
	---Invoked for each Mason package (name or `Package` object) to configure its language server.
	---@param pkg string|{name: string} Either the package name (string) or a Package object
	local function setup_lsp_for_package(pkg)
		local name = type(pkg) == "string" and pkg or pkg.name
		local srv = mason_lspconfig.get_mappings().package_to_lspconfig[name]
		if not srv then
			return
		end

		-- Invoke the handler
		mason_lsp_handler(srv)
	end

	for _, server in ipairs(mason_lspconfig.get_installed_servers()) do
		mason_lsp_handler(server)
	end
	if vim.fn.executable("go") == 1 and vim.fn.executable("gopls") == 1 and not managed.gopls then
		managed.gopls = true
		mason_lsp_handler("gopls")
	end
	-- jdtls may be provisioned outside Mason when the registry snapshot is unavailable.
	if managed.jdtls and local_jdtls then
		mason_lsp_handler("jdtls")
	end

	if M._install_handler then
		mason_registry:off("package:install:success", M._install_handler)
	end
	M._install_handler = vim.schedule_wrap(setup_lsp_for_package)
	mason_registry:on("package:install:success", M._install_handler)
end

return M
