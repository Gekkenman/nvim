-- Switch between open files and close them. The keys for this are in remap.lua
local M = {}

-- files should not open in the sidebar or the debugger windows
local function switch(cmd)
	local sidebar = require("config.sidebar")
	local current = vim.api.nvim_get_current_win()
	if not sidebar.is_normal(current) then
		sidebar.go_to_normal_window(current)
	end
	vim.cmd(cmd)
end

function M.next()
	switch("bnext")
end

function M.prev()
	switch("bprevious")
end

-- close a file but keep its window. Asks what to do with unsaved changes
function M.delete(buf)
	require("snacks.bufdelete").delete(buf)
end

-- is the empty file in this window the only thing still open?
local function nothing_open()
	local buf = vim.api.nvim_get_current_buf()
	for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
		if info.bufnr ~= buf then
			return false
		end
	end
	return vim.api.nvim_buf_get_name(buf) == ""
		and vim.bo[buf].buftype == ""
		and not vim.bo[buf].modified
		and vim.api.nvim_buf_line_count(buf) == 1
		and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
end

-- turn the empty file into the home screen, looking the same as when nvim starts
local function go_home()
	local home, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		if win ~= home then
			vim.api.nvim_win_close(win, false) -- splits that show the same empty file
		end
	end

	-- hide the bars at the top and bottom, until you open something
	local group = vim.api.nvim_create_augroup("home_screen_bars", { clear = true })
	local tabline, statusline = vim.o.showtabline, vim.o.laststatus
	vim.o.showtabline, vim.o.laststatus = 0, 0
	local function show_bars()
		vim.api.nvim_clear_autocmds({ group = group })
		vim.o.showtabline, vim.o.laststatus = tabline, statusline
	end
	require("snacks.dashboard").open({ buf = buf, win = home })
	vim.api.nvim_create_autocmd("BufWipeout", { group = group, buffer = buf, callback = show_bars })
	vim.api.nvim_create_autocmd("WinEnter", {
		group = group,
		callback = function()
			local win = vim.api.nvim_get_current_win()
			if win ~= home and vim.api.nvim_win_get_config(win).relative == "" then
				show_bars()
			end
		end,
	})
end

-- closing the last file brings you back to the home screen
function M.close()
	local sidebar = require("config.sidebar")
	if vim.w.oil_sidebar then
		sidebar.close()
	elseif vim.bo.filetype ~= "snacks_dashboard" and sidebar.is_normal(vim.api.nvim_get_current_win()) then
		M.delete()
		if nothing_open() then
			go_home()
		end
	end
end

return M
