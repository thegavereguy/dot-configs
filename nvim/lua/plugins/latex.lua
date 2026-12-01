return {
	{
		"lervag/vimtex",
		ft = { "tex", "plaintex", "bib" },
		init = function()
			-- Compile with latexmk (falls back to the system toolchain:
			-- pdflatex/xelatex/lualatex are all installed).
			vim.g.vimtex_compiler_method = "latexmk"
			vim.g.vimtex_compiler_latexmk = {
				executable = "latexmk",
				options = {
					"-pdf", -- switch to "-xelatex" / "-lualatex" for fontspec work
					"-verbose",
					"-file-line-error",
					"-synctex=1",
					"-interaction=nonstopmode",
				},
			}

			-- PDF viewer (zathura). Vimtex builds the whole command itself:
			-- inverse search via -x, forward search via --synctex-forward with
			-- the required line:col:file argument. Do NOT add those flags to
			-- vimtex_view_zathura_options or zathura fails to open the PDF --
			-- use that option only for extra cosmetic flags.
			vim.g.vimtex_view_method = "zathura"

			vim.g.vimtex_quickfix_mode = 0 -- don't pop quickfix on warnings
			vim.g.vimtex_indent_enabled = 1
			vim.g.vimtex_syntax_enabled = 1
			vim.g.vimtex_fold_enabled = 0
		end,
	},

	-- Lazy-load LuaSnip snippet collections for LaTeX:
	-- friendly-snippets (already vendored) + your own snippets/ft tree.
	{
		"L3MON4D3/LuaSnip",
		optional = true,
		config = function()
			pcall(function()
				require("luasnip.loaders.from_vscode").lazy_load()
			end)
			pcall(function()
				require("luasnip.loaders.from_lua").lazy_load({
					paths = vim.fn.expand("~/.config/nvim/snippets/ft"),
				})
			end)
		end,
	},
}
