return {
    "mfussenegger/nvim-dap",
    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
    },
    config = function()
        local dap = require("dap")

        dap.adapters.codelldb = {
            type = "server",
            port = "${port}",
            executable = {
                command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
                args = { "--port", "${port}" },
            },
        }

        dap.adapters.python = {
            type = "executable",
            command = vim.fn.stdpath("data") .. "/mason/bin/debugpy-adapter",
        }

        -- what to start for each language is in config/debug.lua

        -- signs in front of the line
        local signs = {
            DapBreakpoint = { "●", "DiagnosticError" },
            DapBreakpointCondition = { "◆", "DiagnosticWarn" },
            DapBreakpointRejected = { "○", "DiagnosticHint" },
        }
        for name, sign in pairs(signs) do
            vim.fn.sign_define(name, { text = sign[1], texthl = sign[2] })
        end
        vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })

        -- the arrow keys step while debugging, and move the cursor when it is done
        local arrows = {
            ["<Down>"] = { dap.step_over, "Step over" },
            ["<Right>"] = { dap.step_into, "Step into" },
            ["<Left>"] = { dap.step_out, "Step out" },
            ["<S-Up>"] = { function() dap.restart() end, "Restart program" }, -- shift, so you do not press it by accident
        }
        dap.listeners.on_session["arrow_keys"] = function(_, session)
            for key, map in pairs(arrows) do
                if session then
                    vim.keymap.set("n", key, function() map[1]() end, { desc = map[2] })
                else
                    pcall(vim.keymap.del, "n", key)
                end
            end
        end
    end
}
