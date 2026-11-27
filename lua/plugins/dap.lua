vim.pack.add({ "https://github.com/mfussenegger/nvim-dap" })

local dap = require("dap")

dap.adapters["lldb-dap"] = {
  type = "executable",
  command = "xcrun",
  args = { "lldb-dap" },
}

vim.keymap.set("n", "<leader>Db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>Dc", dap.continue, { desc = "Continue debugger" })
vim.keymap.set("n", "<leader>Dn", dap.step_over, { desc = "Step over" })
vim.keymap.set("n", "<leader>Di", dap.step_into, { desc = "Step into" })
vim.keymap.set("n", "<leader>Do", dap.step_out, { desc = "Step out" })
vim.keymap.set("n", "<leader>Dr", dap.repl.toggle, { desc = "Toggle debug console" })
vim.keymap.set("n", "<leader>Dq", function()
  dap.terminate()
end, { desc = "Terminate debugger" })
