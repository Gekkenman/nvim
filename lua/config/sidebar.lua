-- Show oil on the left side. The keys for this are in remap.lua and plugins/oil.lua
local M = {}

local width = 30

local function windows()
	return vim.tbl_filter(function(win)
		return vim.api.nvim_win_get_config(win).relative == "" -- no popups
	end, vim.api.nvim_tabpage_list_wins(0))
end

-- can we open a file in this window? (not in the sidebar or the debugger windows)
function M.is_normal(win)
	local buf = vim.bo[vim.api.nvim_win_get_buf(win)]
	return not vim.w[win].oil_sidebar
		and (buf.buftype == "" or buf.filetype == "oil" or buf.filetype == "snacks_dashboard")
end

-- go to the last used normal window, or make one on the right
function M.go_to_normal_window(from)
	local wins = windows()
	table.insert(wins, 1, vim.fn.win_getid(vim.fn.winnr("#")))
	for _, win in ipairs(wins) do
		if vim.api.nvim_win_is_valid(win) and M.is_normal(win) then
			vim.api.nvim_set_current_win(win)
			return
		end
	end
	vim.cmd("rightbelow vnew")
	vim.bo.bufhidden = "wipe"
	vim.wo.winfixwidth = false
	if vim.w[from].oil_sidebar then
		vim.api.nvim_win_set_width(from, width)
	end
end

function M.open()
	local current = vim.api.nvim_get_current_win()
	for _, win in ipairs(windows()) do
		if vim.w[win].oil_sidebar and win ~= current then
			vim.api.nvim_win_close(win, false)
		end
	end
	vim.cmd("topleft " .. width .. "vsplit")
	vim.w.oil_sidebar = true
	vim.wo.winfixwidth = true
	require("oil").open()
end

-- in a full screen oil this does what oil does by default
function M.close()
	if not vim.w.oil_sidebar then
		require("oil").close()
	elseif #windows() > 1 then
		vim.api.nvim_win_close(0, false)
	else
		vim.w.oil_sidebar = nil
		vim.wo.winfixwidth = false
		require("oil").close()
	end
end

-- "-" closes the sidebar, but goes up a folder in a full screen oil
function M.close_or_parent()
	if vim.w.oil_sidebar then
		M.close()
	else
		require("oil.actions").parent.callback()
	end
end

-- open what is under the cursor. split can be "vertical" or "horizontal"
function M.select(split)
	local opts = split and { [split] = true } or {}
	if vim.w.oil_sidebar then
		local sidebar = vim.api.nvim_get_current_win()
		opts = {
			handle_buffer_callback = function(buf)
				local cmd = "buffer "
				if vim.endswith(vim.api.nvim_buf_get_name(buf), "/") then
					vim.api.nvim_set_current_win(sidebar)
				else
					M.go_to_normal_window(sidebar)
					if split then
						cmd = split == "vertical" and "vertical sbuffer " or "sbuffer "
					end
				end
				local ok, err = pcall(vim.cmd, cmd .. buf)
				if not ok and not err:match("E325:") then -- E325 is the swap file question
					vim.notify(err, vim.log.levels.ERROR)
				end
			end,
		}
	end
	local oil_win = vim.w.oil_sidebar and vim.api.nvim_get_current_win()
	require("oil").select(opts, function()
		-- close the sidebar after opening a file. Going into a folder keeps it open
		if oil_win and vim.api.nvim_win_is_valid(oil_win) and vim.api.nvim_get_current_win() ~= oil_win then
			vim.api.nvim_win_close(oil_win, false)
		end
	end)
end

return M
