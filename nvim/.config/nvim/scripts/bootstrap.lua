-- Invoked by install.sh in a temporary XDG_CONFIG_HOME. Lazy installs missing
-- plugins during startup. Warm the LSP client config, then provision explicit
-- packages because MasonInstall has no reliable error result across versions.
local function progress(label)
	io.stdout:write("\nSTARLIGHT> ", label, "\n")
	io.stdout:flush()
end

local function bootstrap()
	assert(vim.v.errmsg == "", "配置加载错误: " .. tostring(vim.v.errmsg))
	local settings = require("core.settings")
	progress("Lazy · 检查插件")
	-- Let Lazy finish any startup installs/builds before loading optional configs.
	local runner = require("lazy.manage").install({ wait = true, show = false })
	assert(runner and not runner:is_running(), "Lazy 安装未完成")
	progress("Tree-sitter · 解析器")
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
	progress("Mason · 更新索引")
	require("completion.lsp")()
	local registry = require("mason-registry")
	registry.refresh()
	local lsp = require("mason-lspconfig").get_mappings().lspconfig_to_package
	local dap = require("mason-nvim-dap.mappings.source").nvim_dap_to_package
	local packages = { "stylua", "prettier", "shfmt" }
	if vim.fn.executable("/usr/bin/clang-format") ~= 1 then
		packages[#packages + 1] = "clang-format"
	end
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
		end
	end
	local manifest = {}
	local ready = 0
	local function report(name)
		progress(("Mason %d/%d · %s"):format(ready, #packages, name))
	end
	for _, name in ipairs(packages) do
		local pkg = registry.get_package(name)
		if pkg:is_installed() then
			ready = ready + 1
		else
			local state = { attempts = 0, pkg = pkg }
			manifest[name] = state
			local function start_install()
				state.attempts = state.attempts + 1
				pkg:install({}, function(success, err)
					if success then
						return
					elseif state.attempts < 3 then
						vim.schedule(function()
							if not pkg:is_installed() and not pkg:is_installing() then
								start_install()
							end
						end)
					else
						state.err = tostring(err)
					end
				end)
			end
			if not pkg:is_installing() then
				start_install()
			end
		end
	end
	report(next(manifest) or "就绪")
	local missing = {}
	local done = vim.wait(600000, function()
		for name, state in pairs(manifest) do
			if state.pkg:is_installed() then
				manifest[name] = nil
				ready = ready + 1
				report(next(manifest) or "就绪")
			elseif state.err or (state.attempts == 0 and not state.pkg:is_installing()) then
				manifest[name] = nil
				missing[#missing + 1] = name .. ": " .. (state.err or "安装失败")
			end
		end
		return not next(manifest)
	end, 200)
	assert(done, "Mason 安装超时: " .. table.concat(vim.tbl_keys(manifest), ", "))
	assert(#missing == 0, "Mason 安装失败: " .. table.concat(missing, "; "))
	progress("Tree-sitter · 校验解析器")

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
