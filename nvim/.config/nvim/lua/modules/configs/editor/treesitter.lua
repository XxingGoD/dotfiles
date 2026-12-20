local function get_lang(bufnr)
	local filetype = vim.bo[bufnr].filetype
	if filetype == "" then
		return nil
	end

	return vim.treesitter.language.get_lang(filetype)
end

local function has_parser(lang)
	if not lang then
		return false
	end

	local ok, loaded = pcall(vim.treesitter.language.add, lang)
	return ok and loaded == true
end

local function start_treesitter(bufnr)
	if require("core.bigfile").is_big(bufnr) then
		pcall(vim.treesitter.stop, bufnr)
		return nil
	end

	local lang = get_lang(bufnr)
	if not has_parser(lang) then
		return nil
	end

	pcall(vim.treesitter.start, bufnr, lang)
	return lang
end

local function enable_treesitter_folds(bufnr)
	local lang = start_treesitter(bufnr)
	if not lang then
		vim.wo.foldmethod = "manual"
		vim.wo.foldexpr = "0"
		return
	end

	if vim.treesitter.query.get(lang, "folds") then
		vim.wo.foldmethod = "expr"
		vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
	else
		vim.wo.foldmethod = "manual"
		vim.wo.foldexpr = "0"
	end
end

return function()
	require("modules.utils").load_plugin("nvim-treesitter", {})

	local group = vim.api.nvim_create_augroup("nvimdots_treesitter", { clear = true })

	vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
		group = group,
		callback = function(event)
			if vim.bo[event.buf].filetype ~= "" and not require("core.bigfile").is_big(event.buf) then
				enable_treesitter_folds(event.buf)
			end
		end,
	})

	local ts = require("nvim-treesitter")
	local installed = {}
	for _, lang in ipairs(ts.get_installed("parsers")) do
		installed[lang] = true
	end
	local missing = vim.tbl_filter(function(lang)
		return not installed[lang]
	end, require("core.settings").treesitter_deps)
	if #missing > 0 then
		local task = ts.install(missing, { force = true })
		if vim.g.starlight_install then
			assert(task:wait(300000), "Tree-sitter installation failed")
		end
	end
end
