-- Resize the current window with the arrow keys. The key for this is in remap.lua
local M = {}

-- which way each arrow moves the edge, and where to look for the window next to it
local arrows = {
	["<Left>"] = { move = vim.fn.win_move_separator, step = -1, after = "l", before = "h" },
	["<Right>"] = { move = vim.fn.win_move_separator, step = 1, after = "l", before = "h" },
	["<Up>"] = { move = vim.fn.win_move_statusline, step = -1, after = "j", before = "k" },
	["<Down>"] = { move = vim.fn.win_move_statusline, step = 1, after = "j", before = "k" },
}

-- same keys as in remap.lua (nvim can also call Ctrl-j <NL>)
local switch = { ["<C-H>"] = "h", ["<C-J>"] = "j", ["<NL>"] = "j", ["<C-K>"] = "k", ["<C-L>"] = "l" }

local done = { ["<CR>"] = true, ["<kEnter>"] = true, ["<Esc>"] = true, ["<C-C>"] = true }

local function move_edge(arrow)
	local win = vim.fn.winnr()
	-- at the right or bottom of the screen: move the edge on the other side
	if vim.fn.winnr(arrow.after) == win then
		win = vim.fn.winnr(arrow.before)
		if win == vim.fn.winnr() then
			return -- no window next to this one
		end
	end
	arrow.move(win, arrow.step)
end

function M.start()
	-- winlayout does not count popups
	if vim.fn.winlayout()[1] == "leaf" or vim.api.nvim_win_get_config(0).relative ~= "" then
		vim.notify("There is nothing to resize here")
		return
	end
	while true do
		vim.api.nvim_echo({ { "Resize: arrow keys, Ctrl-hjkl = switch window, Enter = done" } }, false, {})
		vim.cmd("redraw")
		local ok, char = pcall(vim.fn.getcharstr)
		local key = ok and vim.fn.keytrans(char)
		if not ok or done[key] then -- not ok is Ctrl-C
			break
		end
		if arrows[key] then
			move_edge(arrows[key])
		elseif switch[key] then
			vim.cmd.wincmd(switch[key])
		end
	end
	vim.api.nvim_echo({ { "" } }, false, {})
end

return M
