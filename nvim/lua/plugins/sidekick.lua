-- sidekick.nvim: AI CLI agents (claude, opencode, …) next to the code.
--
-- How it fits with claudecode.nvim (lua/plugins/claude.lua):
--   * Claude in its own kitty window → claudecode: ,ab / ,as add context,
--     diffs open here.
--   * Claude inside nvim → ,ac here. It starts with --ide, so it connects
--     to claudecode too and its diffs open here as well.
--   * opencode → ,ao inside nvim. sidekick also finds opencode running in
--     another kitty window (,al lists it), and the send keys below type
--     into it over opencode's local HTTP server.
--
-- Send keys type context into the prompt without submitting:
--   ,ah this (symbol / line under cursor)   ,af file   ,av selection
--   ,ap prompt picker: review / fix / explain / tests / diagnostics …
--
-- In the agent window: <C-h> back to the code, <C-.> hide,
-- <C-p> insert a prompt or context (<A-p> in opencode), <C-q> normal mode.
-- Ctrl+B is left to Claude (send a running command to the background).
return {
	{
		"folke/sidekick.nvim",
		opts = {
			-- Next Edit Suggestions need Copilot, which was removed.
			nes = { enabled = false },
			cli = {
				-- watch = true (default) runs :checktime when an agent writes
				-- files; lua/options.lua covers agents running outside nvim.
				picker = "telescope", -- snacks' picker is disabled
				win = {
					layout = "right",
					split = { width = 90 },
					keys = {
						-- Normal mode only: Ctrl+B in terminal mode is Claude's
						-- "run in background" key.
						buffers = { "<c-b>", "buffers", mode = "n", desc = "open buffer picker" },
					},
				},
				tools = {
					claude = { cmd = { "claude", "--ide" } },
				},
			},
		},
		keys = {
			{
				"<c-.>",
				function()
					require("sidekick.cli").focus()
				end,
				mode = { "n", "t", "i", "x" },
				desc = "Agent: focus / unfocus",
			},
			{
				"<leader>at",
				function()
					require("sidekick.cli").toggle()
				end,
				desc = "Agent: toggle window",
			},
			{
				"<leader>al",
				function()
					require("sidekick.cli").select()
				end,
				desc = "Agent: list / start (incl. external opencode)",
			},
			{
				"<leader>ac",
				function()
					require("sidekick.cli").toggle({ name = "claude", focus = true })
				end,
				desc = "Agent: toggle Claude",
			},
			{
				"<leader>ao",
				function()
					require("sidekick.cli").toggle({ name = "opencode", focus = true })
				end,
				desc = "Agent: toggle opencode",
			},
			{
				"<leader>ax",
				function()
					require("sidekick.cli").close()
				end,
				desc = "Agent: close / detach session",
			},
			{
				"<leader>ap",
				function()
					require("sidekick.cli").prompt()
				end,
				mode = { "n", "x" },
				desc = "Agent: pick a prompt",
			},
			{
				"<leader>ah",
				function()
					require("sidekick.cli").send({ msg = "{this}" })
				end,
				mode = { "n", "x" },
				desc = "Agent: send this",
			},
			{
				"<leader>af",
				function()
					require("sidekick.cli").send({ msg = "{file}" })
				end,
				desc = "Agent: send file",
			},
			{
				"<leader>av",
				function()
					require("sidekick.cli").send({ msg = "{selection}" })
				end,
				mode = "x",
				desc = "Agent: send selection",
			},
		},
	},
}
