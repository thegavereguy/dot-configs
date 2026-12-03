-- Numbered toggleterm terminals: open, create, and switch between them.
--
-- Terminals are created on demand and keep their buffer after the job exits,
-- so output can be re-read by opening the same number again.
local M = {}

local SIZE = 15
local DIRECTION = "horizontal"

local function terms()
	return require("toggleterm.terminal")
end

local function get(id)
	return terms().get(id, true)
end

local function create(id)
	return terms().Terminal:new({
		id = id,
		dir = vim.fn.getcwd(),
		direction = DIRECTION,
		size = SIZE,
		close_on_exit = false,
	})
end

---Open terminal `id`, creating it if needed.
---If it is already focused, close it (same as a toggle).
function M.open(id)
	id = tonumber(id)
	if not id then
		return
	end

	local term = get(id) or create(id)

	if not term:is_open() then
		term:open(SIZE, DIRECTION)
	elseif term:is_focused() then
		term:close()
	else
		term:focus()
	end
end

---Create a terminal with the next free id and switch to it.
function M.new()
	local id = 1
	for _, term in ipairs(terms().get_all(true)) do
		id = math.max(id, term.id + 1)
	end
	M.open(id)
	return id
end

---Switch to the next (delta = 1) or previous (delta = -1) terminal.
function M.cycle(delta)
	local all = terms().get_all(true)
	if #all == 0 then
		M.open(1)
		return
	end

	local current = terms().get_focused_id()
	local index = 0
	for i, term in ipairs(all) do
		if term.id == current then
			index = i
			break
		end
	end

	-- Outside a terminal: forward starts at the first, backward at the last.
	if index == 0 then
		index = delta > 0 and 0 or 1
	end

	local next_index = ((index - 1 + delta) % #all) + 1
	M.open(all[next_index].id)
end

---Pick a terminal from the existing ones (Telescope).
function M.picker()
	local all = terms().get_all(true)
	if #all == 0 then
		M.open(1)
		return
	end

	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")

	pickers
		.new({}, {
			prompt_title = "toggleterm",
			finder = finders.new_table({
				results = all,
				entry_maker = function(term)
					local dir = vim.fn.fnamemodify(term.dir or vim.fn.getcwd(), ":~")
					return {
						value = term.id,
						display = ("%d  %-6s %s"):format(term.id, term:is_open() and "open" or "hidden", dir),
						ordinal = ("%d %s"):format(term.id, dir),
					}
				end,
			}),
			sorter = conf.generic_sorter({}),
			previewer = false,
			attach_mappings = function(prompt_bufnr)
				actions.select_default:replace(function()
					local selection = action_state.get_selected_entry()
					actions.close(prompt_bufnr)
					if selection then
						M.open(selection.value)
					end
				end)
				return true
			end,
		})
		:find()
end

return M
