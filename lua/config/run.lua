-- Run the current file. The key for this is in remap.lua
local M = {}
local esc = vim.fn.shellescape

-- find a file in this folder or a parent folder (stops at your home folder)
function M.find_up(name, dir)
	return vim.fs.find(name, { path = dir, upward = true, stop = vim.env.HOME })[1]
end
local find_up = M.find_up

-- how to compile one file (-g is needed by the debugger)
local compilers = {
	c = { "gcc -g -Wall", "-lm" },
	cpp = { "g++ -g -Wall", "" },
	rust = { "rustc -g", "" },
}

-- returns: the command that compiles one file, the program it creates
function M.compile_command(filetype, file)
	local compiler, flags = unpack(compilers[filetype])
	local out = vim.fn.fnamemodify(file, ":r")
	return ("%s %s -o %s %s"):format(compiler, esc(file), esc(out), flags), out
end

-- compile one file, then run it if compiling worked
local function compile_and_run(filetype, file)
	local cmd, out = M.compile_command(filetype, file)
	return cmd .. " && " .. esc(out)
end

-- is this C/C++ file part of a project? returns: "make" or "cmake", project folder
function M.c_project(dir)
	local makefile = find_up("Makefile", dir)
	if makefile then
		for line in io.lines(makefile) do
			if line:match("^run%s*:") and not line:match("^run%s*::?=") then
				return "make", vim.fs.dirname(makefile)
			end
		end
	end
	local cmake = find_up("CMakeLists.txt", dir)
	if cmake then
		return "cmake", vim.fs.dirname(cmake)
	end
end

function M.is_header(file)
	return vim.fn.fnamemodify(file, ":e"):match("^h") ~= nil
end

local function c_family(filetype)
	return function(file, dir)
		local project, root = M.c_project(dir)
		if project == "make" then
			return "make run", root
		elseif project == "cmake" then
			return nil, "This is a CMake project, <leader>rf cannot run it yet"
		end
		if M.is_header(file) then
			return nil, "This is a header file, open a source file to run"
		end
		return compile_and_run(filetype, file), dir
	end
end

-- each function returns: command, folder to run in (or nil, message)
local runners = {
	c = c_family("c"),
	cpp = c_family("cpp"),

	python = function(file, dir)
		if find_up("uv.lock", dir) then
			return "uv run python " .. esc(file), dir
		end
		local venv = find_up(".venv", dir)
		local python = venv and esc(venv .. "/bin/python") or "python"
		return python .. " " .. esc(file), dir
	end,

	rust = function(file, dir)
		local cargo = find_up("Cargo.toml", dir)
		if not cargo then
			return compile_and_run("rust", file), dir
		end
		local name, cmd = esc(vim.fn.fnamemodify(file, ":t:r")), "cargo run"
		if dir:match("/src/bin$") then
			cmd = cmd .. " --bin " .. name
		elseif dir:match("/examples$") then
			cmd = cmd .. " --example " .. name
		elseif vim.uv.fs_stat(dir .. "/bin") then
			-- more than one program: main.rs is named after the package
			local toml = table.concat(vim.fn.readfile(cargo), "\n")
			local package = toml:match('%[package%].-\nname%s*=%s*"([^"]+)"')
			cmd = package and (cmd .. " --bin " .. esc(package)) or cmd
		end
		return cmd, vim.fs.dirname(cargo)
	end,
}

local last_buf -- terminal of the previous run

function M.run_file()
	local runner = runners[vim.bo.filetype]
	local file = vim.api.nvim_buf_get_name(0)
	if not runner or file == "" then
		return vim.notify("Don't know how to run this file", vim.log.levels.WARN)
	end
	vim.cmd("silent update") -- save first

	local cmd, dir = runner(file, vim.fs.dirname(file))
	if not cmd then
		return vim.notify(dir, vim.log.levels.WARN)
	end

	-- close the previous run, then open a terminal at the bottom
	if last_buf and vim.api.nvim_buf_is_valid(last_buf) then
		vim.api.nvim_buf_delete(last_buf, { force = true })
	end
	vim.cmd("botright 15new")
	local buf = vim.api.nvim_get_current_buf()
	last_buf = buf
	vim.fn.jobstart(cmd, {
		term = true,
		cwd = dir,
		on_exit = function()
			-- leave typing mode, so the next key does not close the output
			if vim.api.nvim_get_current_buf() == buf then
				vim.cmd("stopinsert")
			end
		end,
	})
	vim.bo[buf].buflisted = false -- it is not a file, so <Tab> and <leader>x skip it
	vim.keymap.set("n", "q", "<cmd>bdelete!<CR>", { buffer = buf, desc = "Close run window" })
	vim.cmd("startinsert") -- so you can type input
end

return M
