local Options = vim.opt
local global = vim.g -- global variables

Options.number = true
Options.hidden = true
Options.tabstop = 2
Options.shiftwidth = 2
Options.cmdheight = 1
Options.updatetime = 250 -- CursorHold fires sooner (used by the checktime autocmd below)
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

-- Reload buffers changed on disk by agents (Claude Code, opencode, …).
-- 'autoread' is on by default; it only takes effect when something runs
-- :checktime. After a reload, `u` restores the previous version
-- ('undoreload' keeps it for files under 10k lines).
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermLeave", "TermClose", "CursorHold" }, {
	group = vim.api.nvim_create_augroup("agent_checktime", { clear = true }),
	callback = function()
		-- :checktime is not allowed in the command-line window (E11).
		if vim.fn.getcmdwintype() == "" then
			vim.cmd("checktime")
		end
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function(args)
		require("conform").format({ bufnr = args.buf })
	end,
})
