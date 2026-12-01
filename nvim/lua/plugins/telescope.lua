return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			-- Also uses the `rg` binary (and `fd` if installed) from PATH.
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
			"nvim-telescope/telescope-ui-select.nvim",
			"nvim-telescope/telescope-live-grep-args.nvim",
		},
		opts = function()
			local lga_actions = require("telescope-live-grep-args.actions")
			return {
				defaults = {
					path_display = { "truncate" },
					layout_strategy = "flex",
					mappings = {
						i = {
							["<C-j>"] = "move_selection_next",
							["<C-k>"] = "move_selection_previous",
						},
					},
				},
				pickers = {
					find_files = {
						hidden = true,
						file_ignore_patterns = { "^%.git/" },
					},
				},
				extensions = {
					live_grep_args = {
						auto_quoting = true,
						mappings = {
							i = {
								-- Quote the prompt, then add rg flags: "foo" -t cpp
								["<C-q>"] = lga_actions.quote_prompt(),
								-- Quote and restrict by glob: "foo" --iglob **
								["<C-g>"] = lga_actions.quote_prompt({ postfix = " --iglob " }),
							},
						},
					},
				},
			}
		end,
		config = function(_, opts)
			local telescope = require("telescope")
			telescope.setup(opts)
			telescope.load_extension("fzf")
			-- vim.ui.select (code actions, CMake targets, …) opens in Telescope.
			telescope.load_extension("ui-select")
			telescope.load_extension("live_grep_args")
		end,
	},
}
