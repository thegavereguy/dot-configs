-- Render headings, tables, code blocks, checkboxes and callouts in
-- markdown buffers (agent plans, CLAUDE.md, READMEs). The cursor line and
-- insert mode show the raw text. The markdown parsers ship with nvim.
return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		opts = {},
		keys = {
			{ "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Markdown: toggle rendering" },
		},
	},
}
