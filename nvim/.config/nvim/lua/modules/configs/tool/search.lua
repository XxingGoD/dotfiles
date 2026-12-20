return function()
	local vim_path = require("core.global").vim_path
	local extensions = require("telescope").extensions
	local builtins = require("telescope.builtin")
	local prompt_pos = require("telescope.config").values.layout_config.horizontal.prompt_position

	local function grep_searcher(picker)
		return function()
			return picker(vim.uv.cwd() == vim_path and { additional_args = { "--no-ignore" } } or {})
		end
	end

	local pickers = {
		file = {
			{ "Files", function()
				builtins.find_files({ no_ignore = vim.uv.cwd() == vim_path })
			end },
			{
				"Frecency",
				function()
					extensions.frecency.frecency()
				end,
			},
			{ "Oldfiles", builtins.oldfiles },
			{ "Buffers", builtins.buffers },
		},
		pattern = {
			{ "Word in project", grep_searcher(extensions.live_grep_args.live_grep_args) },
			{ "Word under cursor", grep_searcher(builtins.grep_string) },
		},
		git = {
			{ "Branches", builtins.git_branches },
			{ "Commits", builtins.git_commits },
			{ "Commit content", extensions.advanced_git_search.search_log_content },
			{ "Diff current file", extensions.advanced_git_search.diff_commit_file },
		},
		dossier = {
			{ "Sessions", extensions.persisted.persisted },
			{
				"Projects",
				function()
					extensions.projects.projects()
				end,
			},
			{ "Zoxide", extensions.zoxide.list },
		},
		misc = {
			{
				"Colorschemes",
				function()
					builtins.colorscheme({ enable_preview = true })
				end,
			},
			{ "Notify", extensions.notify.notify },
			{ "Undo History", extensions.undo.undo },
		},
	}

	-- Build collections
	local collections = {}
	for kind, list in pairs(pickers) do
		local init = { initial_tab = 1, tabs = {} }
		for _, entry in ipairs(list) do
			table.insert(init.tabs, { name = entry[1], tele_func = entry[2] })
		end
		collections[kind] = init
	end

	require("modules.utils").load_plugin("search", {
		prompt_position = prompt_pos,
		collections = collections,
	})
end
