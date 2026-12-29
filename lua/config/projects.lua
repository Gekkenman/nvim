-- Choose a project and work in it. The key for this is in remap.lua
local M = {}

-- look for projects in these folders
local search_in = { "~/documents" }
-- always in the list
local always = { "~/.config/nvim" }

-- a folder with one of these is a project
local markers = { ".git/HEAD", "Cargo.toml", "pyproject.toml", "manage.py", "CMakeLists.txt", "Makefile" }
local skip = { "target", "node_modules", ".venv" }

local function find_projects()
	local cmd = { "rg", "--files", "--hidden", "--no-ignore", "--no-messages" }
	for _, marker in ipairs(markers) do
		vim.list_extend(cmd, { "--glob", "**/" .. marker })
	end
	for _, folder in ipairs(skip) do
		vim.list_extend(cmd, { "--glob", "!**/" .. folder .. "/**" })
	end
	vim.list_extend(cmd, vim.tbl_map(vim.fs.normalize, search_in))

	local folders = {}
	for file in vim.system(cmd, { text = true }):wait().stdout:gmatch("[^\n]+") do
		folders[vim.fs.dirname((file:gsub("/%.git/HEAD$", "/.git")))] = true
	end

	-- leave out projects inside another project
	local projects = vim.tbl_map(vim.fs.normalize, always)
	for folder in pairs(folders) do
		local inside = false
		for parent in vim.fs.parents(folder) do
			inside = inside or folders[parent] ~= nil
		end
		if not inside then
			table.insert(projects, folder)
		end
	end
	table.sort(projects)
	return projects
end

-- make this the working folder and show what is in it
local function open(folder)
	vim.cmd.cd(vim.fn.fnameescape(folder))
	require("oil").open(folder)
end

function M.pick()
	local actions = require("telescope.actions")
	local config = require("telescope.config").values
	require("telescope.pickers").new({}, {
		prompt_title = "Projects",
		finder = require("telescope.finders").new_table({
			results = find_projects(),
			entry_maker = function(folder)
				local name = vim.fn.fnamemodify(folder, ":~")
				return { value = folder, display = name, ordinal = name }
			end,
		}),
		sorter = config.generic_sorter({}),
		attach_mappings = function(prompt)
			actions.select_default:replace(function()
				local choice = require("telescope.actions.state").get_selected_entry()
				actions.close(prompt)
				if choice then
					open(choice.value)
				end
			end)
			return true
		end,
	}):find()
end

return M
