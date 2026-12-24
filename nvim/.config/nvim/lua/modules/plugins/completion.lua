local completion = {}

completion["stevearc/conform.nvim"] = {
	lazy = true,
	cmd = "ConformInfo",
	opts = {
		formatters_by_ft = {
			c = { "clang-format" },
			cpp = { "clang-format" },
			lua = { "stylua" },
			go = { "goimports", "gofumpt" },
			python = { "ruff_format" },
			sh = { "shfmt" },
			bash = { "shfmt" },
			javascript = { "prettier" },
			javascriptreact = { "prettier" },
			typescript = { "prettier" },
			typescriptreact = { "prettier" },
			vue = { "prettier" },
			css = { "prettier" },
			html = { "prettier" },
			json = { "prettier" },
			jsonc = { "prettier" },
			yaml = { "prettier" },
			markdown = { "prettier" },
		},
		formatters = {
			["clang-format"] = {
				-- The PyPI wheel's RUNPATH can load libraries from the working directory.
				command = vim.fn.executable("/usr/bin/clang-format") == 1 and "/usr/bin/clang-format" or "clang-format",
				prepend_args = function(_, ctx)
					if not vim.fs.root(ctx.dirname, { { ".clang-format", "_clang-format" } }) then
						return { "--style={BasedOnStyle: LLVM, IndentWidth: 4}" }
					end
					return {}
				end,
			},
		},
	},
}

completion["neovim/nvim-lspconfig"] = {
	lazy = true,
	event = { "BufReadPre", "BufNewFile" },
	cmd = { "Format", "FormatToggle", "FormatterToggleFt" },
	config = require("completion.lsp"),
	dependencies = {
		{ "mason-org/mason.nvim" },
		{ "mason-org/mason-lspconfig.nvim" },
		{ "folke/neoconf.nvim" },
		{
			"Jint-lzxy/lsp_signature.nvim",
			config = require("completion.lsp-signature"),
		},
	},
}
completion["nvimdev/lspsaga.nvim"] = {
	lazy = true,
	event = "LspAttach",
	config = require("completion.lspsaga"),
	dependencies = "nvim-tree/nvim-web-devicons",
}
completion["rachartier/tiny-inline-diagnostic.nvim"] = {
	lazy = false,
    config = function() require("completion.tiny-inline-diagnostic")() end,
}
completion["hrsh7th/nvim-cmp"] = {
	lazy = true,
	event = "InsertEnter",
	config = require("completion.cmp"),
	dependencies = {
		{
			"L3MON4D3/LuaSnip",
			build = "make install_jsregexp",
			config = require("completion.luasnip"),
			dependencies = "rafamadriz/friendly-snippets",
		},
		{ "lukas-reineke/cmp-under-comparator" },
		{ "saadparwaiz1/cmp_luasnip" },
		{ "hrsh7th/cmp-nvim-lsp" },
		{ "andersevenrud/cmp-tmux" },
		{ "hrsh7th/cmp-path" },
		{ "f3fora/cmp-spell" },
		{ "hrsh7th/cmp-buffer" },
		{ "kdheepak/cmp-latex-symbols" },
	},
}

return completion
