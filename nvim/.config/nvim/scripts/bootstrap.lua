-- Invoked by install.sh in a temporary XDG_CONFIG_HOME. Lazy installs missing
-- plugins during startup. Mason and Tree-sitter need explicit headless waits.
local function bootstrap()
	assert(vim.v.errmsg == "", vim.v.errmsg)
	local settings = require("core.settings")
	local lazy = require("lazy")
	lazy.load({ plugins = { "nvim-lspconfig", "mason-nvim-dap.nvim" } })
	local plugins = require("lazy.core.config").plugins
	local failed = {}
	for name, plugin in pairs(plugins) do
		if not plugin._.installed or require("lazy.core.plugin").has_errors(plugin) then
			table.insert(failed, name)
		end
	end
	assert(#failed == 0, "插件安装失败: " .. table.concat(failed, ", "))

	local registry = require("mason-registry")
	registry.refresh()
	local lsp = require("mason-lspconfig").get_mappings().lspconfig_to_package
	local dap = require("mason-nvim-dap.mappings.source").nvim_dap_to_package
	local packages = { "clang-format", "stylua", "prettier", "shfmt" }
	if vim.fn.executable("go") == 1 then
		vim.list_extend(packages, { "goimports", "gofumpt" })
	end
	for _, server in ipairs(settings.lsp_deps) do
		packages[#packages + 1] = assert(lsp[server], "Mason 无法解析 LSP: " .. server)
	end
	for _, adapter in ipairs(settings.dap_deps) do
		if adapter ~= "delve" or vim.fn.executable("go") == 1 then
			packages[#packages + 1] = assert(dap[adapter], "Mason 无法解析调试器: " .. adapter)
		end
	end
	local missing = vim.tbl_filter(function(name)
		return not registry.is_installed(name)
	end, packages)
	if #missing > 0 then
		vim.cmd("MasonInstall " .. table.concat(missing, " "))
	end
	for _, name in ipairs(packages) do
		assert(registry.is_installed(name), "Mason 安装失败: " .. name)
	end

	local ts = require("nvim-treesitter")
	local parsers = settings.treesitter_deps
	local installed = ts.get_installed("parsers")
	for _, lang in ipairs(parsers) do
		assert(vim.list_contains(installed, lang), "缺少解析器: " .. lang)
	end
	assert(vim.v.errmsg == "", vim.v.errmsg)
	io.stdout:write(("\nSTARLIGHT: %d 个插件  ·  %d 个解析器  ·  %d 个 Mason 工具\n"):format(vim.tbl_count(plugins), #parsers, #packages))
end

local ok, err = xpcall(bootstrap, debug.traceback)
if not ok then
	io.stderr:write("\n", err, "\n")
	vim.cmd("cquit 1")
end
