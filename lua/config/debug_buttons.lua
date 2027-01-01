-- Clickable buttons above the program output window of the debugger.
-- Hover over a button to see its key.
local M = {}
local dap = require("dap")
local icons = require("dapui.config").controls.icons

-- "stopped": only works when the program is paused, "session": works while debugging
local buttons = {
	{
		icon = function() return M.running() and icons.pause or icons.play end,
		name = function()
			if M.running() then
				return "Pause"
			end
			return dap.session() and "Continue  <leader>df" or "Debug again  <leader>dl"
		end,
		hl = "DapUIPlayPause",
		click = function()
			if M.running() then
				-- pausing one thread pauses the whole program, so take the first one
				local session = dap.session()
				session:update_threads(function()
					dap.pause((next(session.threads)))
				end)
			elseif dap.session() then
				dap.continue()
			else
				require("config.debug").last()
			end
		end,
	},
	{ icon = icons.step_over, name = "Step over  ↓", hl = "DapUIStepOver", needs = "stopped", click = function() dap.step_over() end },
	{ icon = icons.step_into, name = "Step into  →", hl = "DapUIStepInto", needs = "stopped", click = function() dap.step_into() end },
	{ icon = icons.step_out, name = "Step out  ←", hl = "DapUIStepOut", needs = "stopped", click = function() dap.step_out() end },
	{ icon = icons.run_last, name = "Restart  Shift+↑", hl = "DapUIRestart", needs = "session", click = function() dap.restart() end },
	{ icon = icons.terminate, name = "Stop  <leader>dq", hl = "DapUIStop", needs = "session", click = function() require("config.debug").stop() end },
}

local hovered -- number of the button under the mouse
local tip -- window that shows the key

local function value(x)
	return type(x) == "function" and x() or x
end

function M.running()
	local session = dap.session()
	return session ~= nil and not session.stopped_thread_id
end

local function available(button)
	if button.needs == "stopped" then
		return dap.session() ~= nil and not M.running()
	end
	return button.needs == nil or dap.session() ~= nil
end

-- the text of the bar, Neovim calls this each time it draws the window
function M.bar()
	local bar = ""
	for i, button in ipairs(buttons) do
		local hl = not available(button) and "DapUIUnavailable" or i == hovered and "PmenuSel" or button.hl
		bar = bar .. ("%%#%s#%%%d@v:lua.require'config.debug_buttons'.click@  %s  %%X"):format(hl, i, value(button.icon))
	end
	return bar .. "%#Normal#"
end

function M.click(i)
	-- wait until Neovim is done with the mouse click
	vim.schedule(function()
		if available(buttons[i]) then
			buttons[i].click()
		end
	end)
end

local function output_window()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dapui_console" then
			return win
		end
	end
end

-- which button is under the mouse? returns: its number, its first column on the screen
local function button_at_mouse(win)
	local mouse = vim.fn.getmousepos()
	if not win or mouse.winid ~= win or mouse.winrow ~= 1 then
		return
	end
	local col = 1
	for i, button in ipairs(buttons) do
		local width = vim.fn.strdisplaywidth(value(button.icon)) + 4
		if mouse.wincol >= col and mouse.wincol < col + width then
			return i, mouse.screencol - (mouse.wincol - col)
		end
		col = col + width
	end
end

local function close_tip()
	if tip and vim.api.nvim_win_is_valid(tip) then
		vim.api.nvim_win_close(tip, true)
	end
	tip = nil
end

local function on_mouse_move()
	local win = output_window()
	local i, col = button_at_mouse(win)
	if i == hovered then
		return
	end
	hovered = i
	close_tip()
	if i then
		local text = " " .. value(buttons[i].name) .. " "
		local buf = vim.api.nvim_create_buf(false, true)
		vim.bo[buf].bufhidden = "wipe"
		vim.api.nvim_buf_set_lines(buf, 0, -1, false, { text })
		tip = vim.api.nvim_open_win(buf, false, {
			relative = "editor",
			row = math.max(vim.api.nvim_win_get_position(win)[1] - 3, 0),
			col = col - 1,
			width = vim.fn.strdisplaywidth(text),
			height = 1,
			style = "minimal",
			border = "rounded",
			focusable = false,
			noautocmd = true,
		})
		-- same background as the code, or it sticks out behind the round corners
		vim.wo[tip].winhighlight = "NormalFloat:Normal,FloatBorder:Normal"
	end
	vim.cmd("redrawstatus!")
end

-- only follow the mouse while the debugger windows are open
local following = false
local function update()
	local win = output_window()
	if win then
		vim.wo[win].winbar = "%{%v:lua.require'config.debug_buttons'.bar()%}"
	end
	if (win ~= nil) == following then
		return
	end
	following = win ~= nil
	vim.o.mousemoveevent = following
	if following then
		vim.keymap.set({ "n", "x", "i", "t" }, "<MouseMove>", on_mouse_move, { desc = "Show key of debugger button" })
	else
		vim.keymap.del({ "n", "x", "i", "t" }, "<MouseMove>")
		hovered = nil
		close_tip()
	end
end

function M.setup()
	local group = vim.api.nvim_create_augroup("debug_buttons", {})
	vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType", "WinClosed", "TabEnter" }, {
		group = group,
		callback = vim.schedule_wrap(update),
	})

	-- draw the buttons again when the program pauses, continues or ends
	local redraw = vim.schedule_wrap(function()
		update()
		if hovered then -- the button may have a new name now
			hovered = nil
			on_mouse_move()
		end
		vim.cmd("redrawstatus!")
	end)
	for _, event in ipairs({ "event_stopped", "event_continued", "continue", "next", "stepIn", "stepOut" }) do
		dap.listeners.after[event]["debug_buttons"] = redraw
	end
	dap.listeners.on_session["debug_buttons"] = redraw
end

return M
