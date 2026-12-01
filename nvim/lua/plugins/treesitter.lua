return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- the main branch doesn't support lazy-loading
		build = ":TSUpdate",
		config = function()
			-- Parsers/queries go to stdpath("data")/site. Needs the tree-sitter CLI.
			local ts = require("nvim-treesitter")
			ts.setup()

			local function start(buf)
				pcall(vim.treesitter.start, buf)
			end

			-- Highlight every buffer that has a parser; install missing parsers
			-- on first use.
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang then
						return
					end
					if vim.treesitter.language.add(lang) then
						start(args.buf)
					elseif vim.list_contains(ts.get_available(), lang) then
						ts.install(lang):await(function()
							vim.schedule(function()
								if vim.api.nvim_buf_is_valid(args.buf) then
									start(args.buf)
								end
							end)
						end)
					end
				end,
			})
		end,
	},
}
