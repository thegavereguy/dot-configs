local Options = vim.opt
local global = vim.g -- global variables

Options.number = true
Options.hidden = true
Options.tabstop = 2
Options.shiftwidth = 2
Options.cmdheight = 1
-- Options.updatetime = 300
Options.completeopt = { "menuone", "noinsert", "noselect" }
Options.showmode = false -- hides the current mode from the bar
Options.termguicolors = true
Options.pumheight = 15
Options.smartindent = true
Options.smartcase = true
Options.undofile = true
Options.cursorline = true
Options.signcolumn = "yes"
Options.wrap = false
Options.scrolloff = 10 -- minimum lines visualized above and below the cursor
Options.sidescrolloff = 10 -- same thing but horizontaly
Options.foldcolumn = "auto" -- imposta la colonna per visualizzare le ripiegature

Options.foldmethod = "expr"
Options.foldexpr = "v:lua.vim.treesitter.foldexpr()"
Options.foldenable = false

if global.neovide then
	global.neovide_scale_factor = 0.8
end

-- autocommands
-- Da problemi con cmaketools, notifica persistente dopo esecuzione
-- vim.notify = require("notify")

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function(args)
		require("conform").format({ bufnr = args.buf })
	end,
})
