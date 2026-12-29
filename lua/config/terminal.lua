-- Make the edge around nvim the same solid color as nvim itself (only in kitty).
-- nvim draws whole characters, so a thin strip is left over that shows kitty's see-through background.
-- To turn this off, remove the line that loads this file in init.lua.
-- It also needs the lines about opacity in ~/.config/kitty/custom.conf
local window = vim.env.KITTY_WINDOW_ID
if not window then
	return
end

-- toggle: go back to the opacity from kitty's config
local function opacity_code(toggle)
	return "\27P@kitty-cmd" .. vim.json.encode({
		cmd = "set-background-opacity",
		version = { 0, 14, 2 },
		no_response = true,
		payload = { opacity = 1, toggle = toggle, match_window = "id:" .. window },
	}) .. "\27\\"
end

local function solid()
	local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
	if bg and #vim.api.nvim_list_uis() > 0 then
		vim.api.nvim_ui_send(opacity_code(false) .. ("\27]11;#%06x\27\\"):format(bg))
	end
end

local function reset()
	if #vim.api.nvim_list_uis() > 0 then
		vim.api.nvim_ui_send("\27]111\27\\" .. opacity_code(true))
	end
end

local group = vim.api.nvim_create_augroup("solid-terminal", {})
vim.api.nvim_create_autocmd({ "UIEnter", "ColorScheme", "VimResume" }, { group = group, callback = solid })
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { group = group, callback = reset })
