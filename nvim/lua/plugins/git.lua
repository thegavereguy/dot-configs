-- Reviewing agent changes:
--   ,hq    every changed hunk in the repo → quickfix list
--   A-j/k  step through the quickfix list (lua/keymaps.lua)
--   ,hs    stage the hunk under the cursor (keep it), ,hr reset it (drop it)
--   ,hv    diffview of all uncommitted changes, side by side
return {
	{ "kdheepak/lazygit.nvim" },
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			current_line_blame = true, -- replaces git-blame.nvim
			on_attach = function(buf)
				local gs = require("gitsigns")
				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
				end
				map("n", "<leader>hj", function()
					gs.nav_hunk("next")
				end, "Next hunk")
				map("n", "<leader>hk", function()
					gs.nav_hunk("prev")
				end, "Previous hunk")
				map("n", "<leader>hp", gs.preview_hunk_inline, "Preview hunk")
				map("n", "<leader>hs", gs.stage_hunk, "Stage / unstage hunk")
				map("v", "<leader>hs", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Stage / unstage selected lines")
				map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
				map("v", "<leader>hr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Reset selected lines")
				map("n", "<leader>hR", gs.reset_buffer, "Reset buffer")
				map("n", "<leader>hb", function()
					gs.blame_line({ full = true })
				end, "Blame line (full commit)")
				map("n", "<leader>hd", gs.diffthis, "Diff buffer against index")
			end,
		},
		keys = {
			-- Global, so it works from any buffer (gitsigns loads on its own).
			{
				"<leader>hq",
				function()
					require("gitsigns").setqflist("all")
				end,
				desc = "All changed hunks → quickfix",
			},
		},
	},
	{
		"sindrets/diffview.nvim",
		cmd = { "DiffviewOpen", "DiffviewFileHistory" },
		keys = {
			{
				"<leader>hv",
				function()
					if require("diffview.lib").get_current_view() then
						vim.cmd("DiffviewClose")
					else
						vim.cmd("DiffviewOpen")
					end
				end,
				desc = "Diffview: toggle uncommitted changes",
			},
			{ "<leader>hf", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview: file history" },
		},
	},
}
