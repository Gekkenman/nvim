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

function M.close()
	local sidebar = require("config.sidebar")
	if vim.w.oil_sidebar then
		sidebar.close()
	elseif sidebar.is_normal(vim.api.nvim_get_current_win()) then
		M.delete()
	end
end

return M
