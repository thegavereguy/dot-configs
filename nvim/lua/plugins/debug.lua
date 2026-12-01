return {
	{
		"mfussenegger/nvim-dap",
		dependencies = { "rcarriga/nvim-dap-ui", "nvim-neotest/nvim-nio" },
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/"

			dap.adapters.codelldb = {
				type = "server",
				port = "${port}",
				executable = {
					command = mason_bin .. "codelldb",
					args = { "--port", "${port}" },
				},
			}
			-- :MasonInstall debugpy
			dap.adapters.debugpy = {
				type = "executable",
				command = mason_bin .. "debugpy-adapter",
			}
			dap.configurations.python = {
				{
					type = "debugpy",
					request = "launch",
					name = "Launch file",
					program = "${file}",
					pythonPath = function()
						local venv = os.getenv("VIRTUAL_ENV")
						if venv then
							return venv .. "/bin/python"
						end
						return vim.fn.exepath("python3")
					end,
				},
			}

			dap.configurations.cpp = {
				{
					name = "Launch file",
					type = "codelldb",
					request = "launch",
					program = function()
						return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
				},
			}

			dapui.setup({
				layouts = {
					{
						elements = {
							{ id = "scopes", size = 0.50 },
							{ id = "breakpoints", size = 0.25 },
							{ id = "stacks", size = 0.25 },
						},
						position = "left",
						size = 40,
					},
					{
						elements = { { id = "console", size = 1 } },
						position = "bottom",
						size = 20,
					},
				},
			})
		end,
	},
}
