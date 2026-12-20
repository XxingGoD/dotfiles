-- Invoked by install.sh in a temporary XDG_CONFIG_HOME. Lazy installs missing
-- plugins during startup. Warm the LSP client config, then provision explicit
-- packages because MasonInstall has no reliable error result across versions.
local function bootstrap()
	assert(vim.v.errmsg == "", "配置加载错误: " .. tostring(vim.v.errmsg))
	local settings = require("core.settings")
	local lazy = require("lazy")
	-- Let Lazy finish any startup installs/builds before loading optional configs.
	local runner = require("lazy.manage").install({ wait = true, show = false })
	assert(runner and not runner:is_running(), "Lazy 安装未完成")
	require("lazy.core.loader").load({ "nvim-lspconfig", "mason-nvim-dap.nvim", "nvim-treesitter" }, {})
	local plugins = require("lazy.core.config").plugins
	local failed = {}
	for name, plugin in pairs(plugins) do
		if not plugin._.installed or require("lazy.core.plugin").has_errors(plugin) then
			failed[#failed + 1] = name
		end
	end
	assert(#failed == 0, "插件安装失败: " .. table.concat(failed, ", "))
	-- Start the LSP config and Mason registry before direct package requests.
	require("completion.lsp")()
	local registry = require("mason-registry")
	registry.refresh()
	local lsp = require("mason-lspconfig").get_mappings().lspconfig_to_package
	local dap = require("mason-nvim-dap.mappings.source").nvim_dap_to_package
	local packages = { "clang-format", "stylua", "prettier", "shfmt" }
	local optional = { "vim", "vint" }
	if vim.fn.executable("go") == 1 then
		vim.list_extend(packages, { "goimports", "gofumpt" })
	end
	local jdtls_local = vim.fn.isdirectory(vim.fs.joinpath(vim.fn.stdpath("data"), "tools", "jdtls-1.65.0")) == 1
	for _, server in ipairs(settings.lsp_deps) do
		local name = assert(lsp[server], "Mason 无法解析 LSP: " .. server)
		if not (server == "jdtls" and jdtls_local) then
			packages[#packages + 1] = name
		end
	end
	for _, adapter in ipairs(settings.dap_deps) do
		local name = assert(dap[adapter], "Mason 无法解析调试器: " .. adapter)
		if adapter ~= "delve" or vim.fn.executable("go") == 1 then
			packages[#packages + 1] = name
		else
			optional[#optional + 1] = name
		end
	end
	local manifest = {}
	for _, name in ipairs(packages) do
		local ok, pkg = pcall(registry.get_package, name)
		if not ok then
			if vim.tbl_contains(optional, name) then
				print("STARLIGHT warning: 跳过可选 Mason 工具 " .. name)
			else
				assert(ok, "Mason 找不到软件包: " .. name)
			end
		elseif not pkg:is_installed() and not pkg:is_installing() then
			manifest[name] = { ok = nil, attempts = 0 }
			local function start_install()
				manifest[name].attempts = manifest[name].attempts + 1
				manifest[name].ok = nil
				manifest[name].err = nil
				pkg:install({}, function(success, err)
					if success then
						manifest[name].ok = true
					elseif manifest[name].attempts < 3 then
						vim.schedule(function()
							if not pkg:is_installed() and not pkg:is_installing() then
								start_install()
							end
						end)
					else
						manifest[name].ok = false
						manifest[name].err = tostring(err)
					end
				end)
			end
			start_install()
		end
	end
	local function pending()
		local running = false
		local missing = {}
		for name, state in pairs(manifest) do
			local ok, pkg = pcall(registry.get_package, name)
			local installed = ok and pkg:is_installed()
			local installing = ok and pkg:is_installing()
			if not installed and (state.ok == nil or installing) then
				running = true
			elseif not state.ok and not installed then
				missing[#missing + 1] = name .. " (" .. tostring(state.err) .. ")"
			elseif not installed then
				missing[#missing + 1] = name
			end
		end
		table.sort(missing)
		return running, missing
	end
	local running, missing = pending()
	local started = vim.uv.now()
	while running do
		if not vim.wait(60000, function()
			running, missing = pending()
			return not running
		end, 200) then
			if vim.uv.now() - started > 600000 then
				local waiting = {}
				for name, _ in pairs(manifest) do
					waiting[#waiting + 1] = name
				end
				table.sort(waiting)
				error("Mason 安装超时: " .. table.concat(waiting, ", "))
			end
		end
	end
	assert(#missing == 0, "Mason 安装失败: " .. table.concat(missing, "; "))

	local ts = require("nvim-treesitter")
	local wanted = {}
	local installed = ts.get_installed("parsers")
	for _, name in ipairs(settings.treesitter_deps) do
		if not vim.list_contains(installed, name) then
			wanted[#wanted + 1] = name
		end
	end
	if #wanted > 0 then
		local task = ts.install(wanted)
		assert(task:wait(300000), "Tree-sitter 解析器安装失败: " .. table.concat(wanted, ", "))
	end
	installed = ts.get_installed("parsers")
	for _, lang in ipairs(settings.treesitter_deps) do
		assert(vim.list_contains(installed, lang), "缺少解析器: " .. lang)
	end
	assert(vim.v.errmsg == "", vim.v.errmsg)
	io.stdout:write(("\nSTARLIGHT: %d 个插件  ·  %d 个解析器  ·  %d 个 Mason 工具\n"):format(vim.tbl_count(plugins), #settings.treesitter_deps, #packages))
end

local ok, err = xpcall(bootstrap, debug.traceback)
if not ok then
	io.stderr:write("\n", err, "\n")
	vim.cmd("cquit 1")
end
