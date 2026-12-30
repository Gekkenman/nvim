-- The drawing, name and menu you see when nvim opens without a file. Shown by plugins/snacks.lua
local M = {}

M.width = 66 -- as wide as the planet

local planet = [[

                                ::
                         .-+*#***++++=-.     ....:::::::::::..
                       -+###########**++=::::=----------.:------
                     :*#%%%%@@@%%%##**+==-:.=++++++++++++= .----.
                    +%@@@@@@@@%%##**++===-::     ::+++++++:.---:
                   +%@@@@%%%###******+++==-:.      =+++++::--:.
               ..:-################***+==-:.     .=+++=-:--:
            .:---=+**####%%%%%%###*++==--:..  .-+++=-:--:.
        .:--:-=+++=*##%%%%%###**+++===--::.:=+++=---:.
      :--:-=+++=.  *####****++++++=======+++=---:..
   .:--::+++++=    :=++++++++++++++++++===:-:..
  :---.:+++++++::   :==++++++++++=+==--:..
 .----. =+++++++++++++++++++==---::..
  ------:.----------=::-::::::...
    ..:::::::::::....]]

-- which part each character above belongs to:
-- p = planet, r = inner ring, o = outer ring
local parts = [[

                                pp
                         ppppppppppppppp     ooooooooooooooooo
                       pppppppppppppppppppoooooooooooooooooooooo
                     ppppppppppppppppppppppprrrrrrrrrrrrrr oooooo
                    pppppppppppppppppppppppp     rrrrrrrrrrooooo
                   pppppppppppppppppppppppppp      rrrrrrrooooo
               ooooppppppppppppppppppppppppp     rrrrrrroooo
            ooooorrppppppppppppppppppppppppp  prrrrrrooooo
        ooooorrrrrrppppppppppppppppppppppppprrrrrroooo
      oooorrrrrrr  ppppppppppppppppppppprrrrrrooooo
   ooooorrrrrrr    pppppppppppppppprrrrrroooopp
  ooooorrrrrrrrrr   ppppppprrrrrrrrroooopp
 oooooo rrrrrrrrrrrrrrrrrrrrroooooppp
  oooooooorrrrrrrrroooooooopppppp
    ooooooooooooooooo]]

local name = [[
█▀▀▀▀ █▀▀▀ █ ▄▀ █ ▄▀ █▀▀▀ █▄  █ █▄ ▄█ ▄▀▀▀▄ █▄  █
█  ▀█ █▀▀  █▀▄  █▀▄  █▀▀  █ ▀▄█ █ ▀ █ █▀▀▀█ █ ▀▄█
▀▀▀▀▀ ▀▀▀▀ ▀  ▀ ▀  ▀ ▀▀▀▀ ▀   ▀ ▀   ▀ ▀   ▀ ▀   ▀]]

-- the planet gets lighter from the shadow to the lit side
local shades = {
	["."] = 1, [":"] = 1, ["-"] = 2, ["="] = 3, ["+"] = 4,
	["*"] = 5, ["#"] = 6, ["%"] = 7, ["@"] = 8,
}

-- colors that fit the kanagawa theme
local colors = {
	StartPlanet1 = "#5C4433",
	StartPlanet2 = "#7A5638",
	StartPlanet3 = "#A06A3C",
	StartPlanet4 = "#C98246",
	StartPlanet5 = "#FFA066",
	StartPlanet6 = "#E6B577",
	StartPlanet7 = "#E6C384",
	StartPlanet8 = "#F5E6B8",
	StartRing = "#7E9CD8",
	StartOuterRing = "#957FB8",
	StartStar = "#DCD7BA",
	StartDimStar = "#727169",
	StartName = "#FFA066",
	StartKey = "#FFA066",
	StartText = "#DCD7BA",
}

local function set_colors()
	for group, color in pairs(colors) do
		vim.api.nvim_set_hl(0, group, { fg = color, bold = group == "StartKey" })
	end
end

local function color_of(part, char)
	if part == "p" then
		return "StartPlanet" .. (shades[char] or 1)
	end
	return ({ r = "StartRing", o = "StartOuterRing" })[part]
end

-- the drawing as pieces of colored text. Neighbours with the same color are one piece, that draws faster
local function colored_planet()
	local text = {}
	local part_lines = vim.split(parts, "\n")
	for row, line in ipairs(vim.split(planet, "\n")) do
		line = line .. (" "):rep(M.width - #line) -- every line equally wide, or centering bends the drawing
		local piece
		for col = 1, M.width do
			local char = line:sub(col, col)
			local color = color_of(part_lines[row]:sub(col, col), char)
			if piece and piece.hl == color then
				piece[1] = piece[1] .. char
			else
				piece = { char, hl = color }
				table.insert(text, piece)
			end
		end
		table.insert(text, { "\n" })
	end
	table.remove(text) -- no empty line at the end
	return text
end

-- fill the empty space of the whole window with stars
local star_space = vim.api.nvim_create_namespace("start_screen_stars")
local star_chars = { ".", "·", ".", "·", "+", "*", "'" }
local block_width, block_height = 11, 3 -- one star in each block this size. Smaller = more stars

-- gives random numbers from 0 up to max, but the same ones every time, so the stars don't jump around
local function random_numbers(start)
	local seed = start * 7919
	local function next_number(max)
		seed = seed * 16807 % 2147483647
		return math.floor(seed / 2147483647 * max)
	end
	next_number(1) -- the first one is not random enough
	return next_number
end

local function draw_stars(dashboard)
	local buf, win = dashboard.buf, dashboard.win
	local width, height = vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win)
	vim.api.nvim_buf_clear_namespace(buf, star_space, 0, -1)

	-- add empty lines down to the bottom of the window, so stars fit there too
	local missing = height - vim.api.nvim_buf_line_count(buf)
	if missing > 0 then
		vim.bo[buf].modifiable = true
		vim.api.nvim_buf_set_lines(buf, -1, -1, false, vim.fn["repeat"]({ "" }, missing))
		vim.bo[buf].modifiable = false
	end
	-- tell snacks about them too, or it gives an error when the cursor goes below the menu
	for row = #dashboard.lines + 1, height do
		dashboard.lines[row] = ""
	end

	-- where the drawing and text are on each line
	local used = {}
	for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, height, false)) do
		if line:find("%S") then
			used[row] = { #line:match("^ *"), vim.fn.strdisplaywidth((line:gsub(" +$", ""))) }
		end
	end
	local function is_free(row, col)
		for near = row - 1, row + 1 do
			local span = used[near]
			if span and col >= span[1] - 2 and col < span[2] + 2 then
				return false
			end
		end
		return true
	end

	for top = 1, height, block_height do
		local random = random_numbers(top)
		for left = 0, width - 1, block_width do
			local row = top + random(block_height)
			local col = left + random(block_width)
			local char = star_chars[random(#star_chars) + 1]
			local color = random(2) == 0 and "StartStar" or "StartDimStar"
			if row <= height and col < width and is_free(row, col) then
				vim.api.nvim_buf_set_extmark(buf, star_space, row - 1, 0, {
					virt_text = { { char, color } },
					virt_text_win_col = col,
				})
			end
		end
	end
end

local menu = {
	{ "p", "Projects", function() require("config.projects").pick() end },
	{ "f", "Find file", ":Telescope find_files" },
	{ "g", "Search text", ":Telescope live_grep" },
	{ "-", "Browse folder", function() require("config.sidebar").open() end },
	{ "q", "Quit", ":qa" },
}

-- keep the bottom right empty on the home screen: no line number (ruler)
-- and no flickering keys when you move (showcmd). Files still show both
local corner_group = vim.api.nvim_create_augroup("start_screen_corner", { clear = true })
for event, show in pairs({ Opened = false, Closed = true }) do
	vim.api.nvim_create_autocmd("User", {
		pattern = "SnacksDashboard" .. event,
		group = corner_group,
		callback = function()
			vim.o.ruler = show
			vim.o.showcmd = show
		end,
	})
end

-- hide the bars at the top and bottom when the home screen is the only window.
-- They come back when you open a file or the sidebar
local bars -- how the bars were before hiding them

local function show_bars()
	if bars then
		vim.o.showtabline, vim.o.laststatus = bars.top, bars.bottom
		bars = nil
	end
end

local function is_popup(win)
	return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function update_bars()
	if is_popup(0) then
		return
	elseif vim.bo.filetype ~= "snacks_dashboard" then
		return show_bars()
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if win ~= vim.api.nvim_get_current_win() and not is_popup(win) then
			return show_bars()
		end
	end
	if vim.o.laststatus ~= 0 then -- when nvim starts, snacks already hides them
		bars = { top = vim.o.showtabline, bottom = vim.o.laststatus }
		vim.o.showtabline, vim.o.laststatus = 0, 0
	end
end

local bars_group = vim.api.nvim_create_augroup("start_screen_bars", { clear = true })
vim.api.nvim_create_autocmd("WinEnter", { group = bars_group, callback = update_bars })
vim.api.nvim_create_autocmd("User", { pattern = "SnacksDashboardOpened", group = bars_group, callback = update_bars })
vim.api.nvim_create_autocmd("User", { pattern = "SnacksDashboardClosed", group = bars_group, callback = show_bars })

-- leave out what does not fit. This runs again when the window changes size
function M.sections(dashboard)
	set_colors()
	local height = vim.api.nvim_win_get_height(dashboard.win)
	local width = vim.api.nvim_win_get_width(dashboard.win)
	-- when it is drawn: always show it from the top, and add the stars
	vim.wo[dashboard.win][0].scrolloff = 0
	vim.schedule(function()
		if vim.api.nvim_win_is_valid(dashboard.win) and vim.api.nvim_win_get_buf(dashboard.win) == dashboard.buf then
			vim.api.nvim_win_call(dashboard.win, function() vim.fn.winrestview({ topline = 1 }) end)
			draw_stars(dashboard)
		end
	end)

	local sections = {}
	if height >= 28 and width >= M.width then
		table.insert(sections, { text = colored_planet(), padding = 2 })
	end
	if height >= 10 and width >= 49 then
		table.insert(sections, { text = { name, hl = "StartName" }, align = "center", padding = 1 })
	end
	for _, item in ipairs(menu) do
		table.insert(sections, {
			key = item[1],
			action = item[3],
			align = "center",
			text = { { item[2], hl = "StartText", width = 26 }, { item[1], hl = "StartKey" } },
		})
	end
	return sections
end

return M
