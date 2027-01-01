return {
	"rcarriga/nvim-dap-ui",
	event = "VeryLazy",
	dependencies = {
		"mfussenegger/nvim-dap",
		"nvim-neotest/nvim-nio"
	},
	config = function()
		local dap, dapui = require("dap"), require("dapui")

		dapui.setup({
			controls = { enabled = false }, -- we use our own buttons, see config/debug_buttons.lua
			layouts = {
				{
					position = "left",
					size = 40,
					elements = {
						{ id = "scopes", size = 0.5 }, -- variables
						{ id = "stacks", size = 0.25 },
						{ id = "breakpoints", size = 0.25 },
					},
				},
				{
					position = "bottom",
					size = 10,
					elements = { "console" }, -- program output
				},
			},
		})

		require("config.debug_buttons").setup()

		-- open when debugging starts. They stay open when the program ends, <leader>dq closes them
		dap.listeners.before.attach.dapui_config = function()
		  dapui.open()
		end
		dap.listeners.before.launch.dapui_config = function()
		  dapui.open()
		end
	end
}
