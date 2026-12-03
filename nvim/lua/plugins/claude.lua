-- Claude Code IDE integration: the same protocol as the VS Code extension.
-- Claude runs in its own kitty window (provider = "none"); this plugin only
-- starts the WebSocket server that Claude connects to. Start Claude with
-- `claude --ide` in the project, or run /ide inside a running session.
-- Claude then sees the current selection and open files, reads LSP
-- diagnostics, and opens proposed edits here as diffs: :w accepts, :q rejects.
return {
	{
		"coder/claudecode.nvim",
		dependencies = { "folke/snacks.nvim" },
		lazy = false, -- the server must be up before Claude looks for an IDE
		opts = {
			terminal = { provider = "none" },
		},
		keys = {
			{ "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: add buffer to context" },
			{ "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude: add selection to context" },
			{ "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", ft = "NvimTree", desc = "Claude: add file to context" },
			{ "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
			{ "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: reject diff" },
			{ "<leader>ai", "<cmd>ClaudeCodeStatus<cr>", desc = "Claude: connection status" },
		},
	},
}
