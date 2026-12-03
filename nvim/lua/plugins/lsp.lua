return {
	{
		"mason-org/mason.nvim",
		dependencies = { "mason-org/mason-lspconfig.nvim" },
		config = function()
			require("mason").setup()
			require("mason-lspconfig").setup({
				ensure_installed = { "texlab" },
				-- `cmake-language-server` (lspconfig name "cmake") is broken with the
				-- pygls 1.x that Mason installs (ImportError: cannot import name
				-- 'LanguageServer'), so neocmakelsp handles CMake instead.
				automatic_enable = { exclude = { "cmake" } },
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			-- CMake: neocmakelsp (installed via `:MasonInstall neocmakelsp`).
			-- Enabled by mason-lspconfig; tuned in .neocmake.toml per project.
			vim.lsp.config("neocmake", {
				root_markers = { ".neocmake.toml", "CMakePresets.json", ".git", "build", "cmake" },
				init_options = {
					format = { enable = true },
					lint = { enable = true },
				},
			})
		end,
	},
	{
		"ray-x/navigator.lua",
		dependencies = { "ray-x/guihua.lua", "nvim-treesitter/nvim-treesitter" },
		config = function()
			local function nav(module, method, arg)
				return function()
					require("navigator." .. module)[method](arg)
				end
			end

			require("navigator").setup({
				-- Keymaps are buffer-local and only set when an LSP client attaches,
				-- so K/gd/… keep their built-in meaning in buffers without a server.
				default_mapping = false,
				keymaps = {
					{ key = "<leader>rn", func = nav("rename", "rename"), desc = "Rename symbol" },
					{
						key = "<leader>gi",
						func = function()
							require("telescope.builtin").lsp_references()
						end,
						desc = "References (Telescope)",
					},
					-- Not navigator.codeAction: it sends vim.Diagnostic objects as the LSP
					-- CodeActionContext, which servers reject on nvim 0.12.
					{ key = "<leader>ca", func = vim.lsp.buf.code_action, mode = { "n", "v" }, desc = "Code action" },
					{ key = "gd", func = nav("definition", "definition_preview", 1000), desc = "Peek definition" },
					{ key = "gD", func = nav("definition", "type_definition_preview", 1000), desc = "Peek type definition" },
					{ key = "<leader>gd", func = nav("definition", "definition"), desc = "Goto definition" },
					{ key = "<leader>gD", func = vim.lsp.buf.type_definition, desc = "Goto type definition" },
					{ key = "<leader>sb", func = nav("diagnostics", "show_buf_diagnostics"), desc = "Buffer diagnostics" },
					{ key = "<leader>sw", func = nav("diagnostics", "show_diagnostics"), desc = "Workspace diagnostics" },
					{ key = "K", func = nav("hover", "hover"), desc = "Hover documentation" },
					{ key = "<leader>o", func = nav("symbols", "side_panel"), desc = "Outline (LSP symbols)" },
				},
				lsp = {
					enable = true,
					-- nvim-lspconfig and mason own the LSP servers; navigator only
					-- adds the navigation UI on top of the clients they start.
					disable_lsp = "all",
					-- conform.nvim already formats on BufWritePre.
					format_on_save = false,
					-- snacks.words already highlights references under the cursor.
					document_highlight = false,
					-- Icons are blanked below, so signs would be empty; keep the
					-- virtual text, which shows the first action's title.
					code_action = { enable = true, sign = false, virtual_text = true, virtual_text_icon = false },
					code_lens_action = { enable = true, sign = false, virtual_text_icon = false },
					-- <S-CR> isn't distinguishable from <CR> in many terminals.
					rename = { style = "floating-preview", confirm = "<CR>" },
					diagnostic_scrollbar_sign = false,
				},
				-- blink.cmp provides signature help while inserting.
				lsp_signature_help = false,
				border = "rounded",
				-- How much to dim the editor behind navigator popups; 100 = no dimming.
				transparency = 100,
				-- Strip the emoji navigator hardcodes into its UI. `icons = false`
				-- only clears the diagnostic list heads and sign glyphs; the rest
				-- are read unconditionally, so they must be blanked explicitly.
				icons = {
					icons = false,
					code_action_icon = "",
					code_lens_action_icon = "",
					diagnostic_head = "",
					diagnostic_err = "",
					diagnostic_warn = "",
					diagnostic_info = "",
					diagnostic_hint = "",
					diagnostic_head_severity_1 = "",
					diagnostic_head_severity_2 = "",
					diagnostic_head_severity_3 = "",
					diagnostic_head_description = "",
					diagnostic_virtual_text = "",
					diagnostic_file = "",
					value_definition = "",
					value_changed = "",
					treesitter_defult = "",
					fold = { prefix = "", separator = "" },
					-- Only the emoji entries; the nerd font glyphs stay as they are.
					match_kinds = {
						associated = "",
						namespace = "",
						field = "",
						module = "",
						flag = "",
					},
				},
			})
			local clients = require("navigator.lspclient.clients")
			local on_filetype = clients.on_filetype
			clients.on_filetype = function()
				if vim.bo.buftype ~= "" then
					return
				end
				return on_filetype()
			end
		end,
	},
	{ "folke/trouble.nvim", opts = {} },
}
