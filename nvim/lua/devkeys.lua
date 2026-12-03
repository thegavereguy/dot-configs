-- Buffer-local run/debug keymaps shared by the after/ftplugin files.
local M = {}

local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { buffer = true, silent = true, desc = desc })
end

---Map `lhs` to run a shell command in toggleterm.
---`build(file, root)` gets the current file and its path without extension,
---both shell-escaped, and returns the command to run.
function M.run(lhs, build, desc)
	map(lhs, function()
		vim.cmd("silent! write")
		local file = vim.fn.shellescape(vim.fn.expand("%"))
		local root = vim.fn.shellescape(vim.fn.expand("%:r"))
		require("toggleterm").exec(build(file, root))
	end, desc)
end

function M.dap()
	map("<F5>", function()
		require("dap").toggle_breakpoint()
	end, "DAP: toggle breakpoint")
	map("<F6>", function()
		require("dap").continue()
	end, "DAP: continue")
	map("<F7>", function()
		require("dapui").toggle()
	end, "DAP: toggle UI")
	map("<F10>", function()
		require("dap").step_into()
	end, "DAP: step into")
	map("<F11>", function()
		require("dap").step_over()
	end, "DAP: step over")
end

return M
