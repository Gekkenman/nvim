-- Debug the current file. The keys for this are in remap.lua
local M = {}
local run = require("config.run")

local function warn(message)
	vim.notify(message, vim.log.levels.WARN)
end

-- save a file if it is open and changed
local function save(file)
	local buf = vim.fn.bufnr(file)
	if buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) then
		vim.api.nvim_buf_call(buf, function() vim.cmd("silent update") end)
	end
end

-- start a compiled program (C, C++, Rust)
local function debug_program(name, program, dir, language)
	require("dap").run({
		name = name,
		type = "codelldb",
		request = "launch",
		program = program,
		cwd = dir,
		sourceLanguages = { language },
	})
end

-- compile one file, then debug it. This also runs again with <leader>dl
local function compile_and_debug(filetype, file, dir)
	debug_program("Debug " .. vim.fs.basename(file), function()
		save(file)
		local cmd, out = run.compile_command(filetype, file)
		local result = vim.system({ "sh", "-c", cmd }, { cwd = dir, text = true }):wait()
		if result.code ~= 0 then
			vim.notify("Compiling failed:\n" .. result.stderr, vim.log.levels.ERROR)
			return require("dap").ABORT
		end
		return out
	end, dir, filetype)
end

local last_was_cargo = false
local last_program = {} -- what you typed last time, for each project

local function c_family(filetype)
	return function(file, dir)
		local project, root = run.c_project(dir)
		if project then
			return debug_program("Debug project", function()
				local program = vim.fn.input("Program to debug: ", last_program[root] or (root .. "/"), "file")
				if vim.fn.executable(program) ~= 1 then
					warn("\nNot a program: " .. program .. " (did you build the project?)")
					return require("dap").ABORT
				end
				last_program[root] = program
				return program
			end, root, filetype)
		end
		if run.is_header(file) then
			return warn("This is a header file, open a source file to debug")
		end
		compile_and_debug(filetype, file, dir)
	end
end

local function debug_python(file, dir, options)
	local venv = run.find_up(".venv", dir)
	require("dap").run(vim.tbl_extend("force", {
		name = "Debug " .. vim.fs.basename(file),
		type = "python",
		request = "launch",
		program = function()
			save(file)
			return file
		end,
		cwd = dir,
		pythonPath = venv and (venv .. "/bin/python") or vim.fn.exepath("python"),
		console = "integratedTerminal",
	}, options or {}))
end

local debuggers = {
	c = c_family("c"),
	cpp = c_family("cpp"),

	rust = function(file, dir)
		if run.find_up("Cargo.toml", dir) then
			last_was_cargo = true
			vim.notify("Looking for programs to debug. No list? rust-analyzer is still loading, try again")
			vim.cmd.RustLsp("debuggables") -- builds, then asks what to debug
		else
			compile_and_debug("rust", file, dir)
		end
	end,

	python = function(file, dir)
		local manage = run.find_up("manage.py", dir)
		if not manage then
			return debug_python(file, dir)
		end
		vim.ui.select({ "This file", "Django server" }, { prompt = "What do you want to debug?" }, function(choice)
			if choice == "This file" then
				debug_python(file, dir)
			elseif choice == "Django server" then
				-- noreload: the debugger cannot follow Django's auto reload
				debug_python(manage, vim.fs.dirname(manage), {
					name = "Debug Django server",
					args = { "runserver", "--noreload" },
					django = true,
				})
			end
		end)
	end,
}

-- start debugging, or continue to the next breakpoint
function M.start()
	local dap = require("dap")
	if dap.session() then
		return dap.continue()
	end
	local debugger = debuggers[vim.bo.filetype]
	local file = vim.api.nvim_buf_get_name(0)
	if not debugger or file == "" then
		return warn("Don't know how to debug this file")
	end
	vim.cmd("silent update") -- save first
	last_was_cargo = false
	debugger(file, vim.fs.dirname(file))
end

-- debug the same program again
function M.last()
	if last_was_cargo and vim.bo.filetype == "rust" then
		vim.cmd("silent update")
		vim.cmd.RustLsp({ "debuggables", bang = true }) -- builds the last choice again
	else
		require("dap").run_last()
	end
end

-- stop debugging and close the debugger windows. Also closes them if the program already ended
function M.stop()
	require("dap").terminate()
	require("dapui").close()
end

return M
