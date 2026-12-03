local opts = { noremap = true, silent = true }

-- Shorten function name
local keymap = vim.api.nvim_set_keymap

vim.g.mapleader = ","
vim.g.maplocalleader = ","

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",

-- Normal --
-- Better window navigation
keymap("n", "<C-h>", "<C-w>h", opts)
keymap("n", "<C-j>", "<C-w>j", opts)
keymap("n", "<C-k>", "<C-w>k", opts)
keymap("n", "<C-l>", "<C-w>l", opts)

-- Resize with arrows
keymap("n", "<C-Up>", ":resize +2<CR>", opts)
keymap("n", "<C-Down>", ":resize -2<CR>", opts)
keymap("n", "<C-Left>", ":vertical resize -2<CR>", opts)
keymap("n", "<C-Right>", ":vertical resize +2<CR>", opts)

-- Navigate buffers
keymap("n", "<S-l>", ":bnext<CR>", opts)
keymap("n", "<S-h>", ":bprevious<CR>", opts)

-- Telescope
local function tb(picker, picker_opts)
	return function()
		require("telescope.builtin")[picker](picker_opts)
	end
end
local function tmap(mode, lhs, fn, desc)
	vim.keymap.set(mode, lhs, fn, { silent = true, desc = desc })
end

tmap("n", "<leader>ff", tb("find_files"), "Find files")
tmap("n", "<leader>lg", function()
	require("telescope").extensions.live_grep_args.live_grep_args()
end, "Live grep (accepts rg flags)")
tmap("n", "<leader>b", tb("buffers"), "Buffers")
tmap("n", "<leader>fr", tb("resume"), "Resume last picker")
tmap("n", "<leader>fo", tb("oldfiles"), "Recent files")
tmap({ "n", "v" }, "<leader>fw", tb("grep_string"), "Grep word / selection")
tmap("n", "<leader>/", tb("current_buffer_fuzzy_find"), "Search in buffer")
tmap("n", "<leader>fh", tb("help_tags"), "Help tags")
tmap("n", "<leader>fk", tb("keymaps"), "Keymaps")
tmap("n", "<leader>fs", tb("lsp_document_symbols"), "Document symbols")
tmap("n", "<leader>fS", tb("lsp_dynamic_workspace_symbols"), "Workspace symbols")
tmap("n", "<leader>fF", tb("lsp_document_symbols", { symbols = { "function", "method" } }), "Functions in file")
tmap("n", "<leader>fi", tb("lsp_implementations"), "Implementations")
tmap("n", "<leader>fI", tb("lsp_incoming_calls"), "Incoming calls (callers)")
tmap("n", "<leader>fO", tb("lsp_outgoing_calls"), "Outgoing calls (callees)")
tmap("n", "<leader>fc", tb("command_history"), "Command history")
tmap("n", "<leader>f\"", tb("registers"), "Registers")
tmap("n", "<leader>fm", tb("marks"), "Marks")
tmap("n", "<leader>fq", tb("quickfix"), "Quickfix list")
tmap("n", "<leader>gs", tb("git_status"), "Git status")
tmap("n", "<leader>gc", tb("git_bcommits"), "Git commits (this file)")
tmap("n", "<leader>z", tb("spell_suggest"), "Spelling suggestions")

-- Lazygit
keymap("n", "<leader>G", ":LazyGit<CR>", opts)

-- Quickfix: step through entries, wrapping around at either end
-- (Alt instead of ]q / [q; used to review the hunks from <leader>hq).
local function qf_step(cmd, wrap)
	return function()
		-- Not on the current entry yet (e.g. a fresh list): go there first,
		-- so the first step doesn't skip entry 1.
		local item = vim.fn.getqflist()[vim.fn.getqflist({ idx = 0 }).idx]
		if item and (item.bufnr ~= vim.api.nvim_get_current_buf() or item.lnum ~= vim.fn.line(".")) then
			pcall(vim.cmd, "cc")
			return
		end
		if not pcall(vim.cmd, cmd) then
			pcall(vim.cmd, wrap)
		end
	end
end
vim.keymap.set("n", "<M-j>", qf_step("cnext", "cfirst"), { silent = true, desc = "Quickfix: next" })
vim.keymap.set("n", "<M-k>", qf_step("cprevious", "clast"), { silent = true, desc = "Quickfix: previous" })

-- Tabs (under <leader>T so the built-in t{char} motion keeps working)
keymap("n", "<leader>Tt", ":tabnew ", { noremap = true })
keymap("n", "<leader>Tn", ":tabnext<CR>", opts)
keymap("n", "<leader>Tp", ":tabprevious<CR>", opts)
keymap("n", "<leader>Tc", ":tabclose<CR>", opts)

-- NvimTree
keymap("n", "<C-N>", ":NvimTreeToggle<CR>", opts)

-- Navigator (LSP UI): buffer-local maps live in lua/plugins/lsp.lua and are
-- set when an LSP client attaches.

-- CMakeTools
keymap("n", "<leader>cmr", ":CMakeRun<CR>", opts)
keymap("n", "<leader>cmb", ":CMakeBuild<CR>", opts)
keymap("n", "<leader>cmt", ":CMakeRunTest<CR>", opts)

-- Toggleterm: numbered terminals
-- Normal mode uses <leader>t…; terminal mode uses <C-\>… instead, so typing
-- a comma (the leader) in a shell isn't delayed by a pending mapping.
local function term_map(suffix, fn, desc)
	vim.keymap.set("n", "<leader>t" .. suffix, fn, { silent = true, desc = desc })
	vim.keymap.set("t", "<C-\\>" .. suffix, fn, { silent = true, desc = desc })
end

for i = 1, 9 do
	term_map(tostring(i), function()
		require("terminals").open(i)
	end, "Terminal " .. i .. ": open/toggle")
end
term_map("n", function()
	require("terminals").cycle(1)
end, "Terminal: next")
term_map("p", function()
	require("terminals").cycle(-1)
end, "Terminal: previous")
term_map("N", function()
	require("terminals").new()
end, "Terminal: new")
term_map("l", function()
	require("terminals").picker()
end, "Terminal: list")
vim.keymap.set("t", "<C-\\>d", "<cmd>ToggleTerm<CR>", { silent = true, desc = "Toggle terminal" })
