vim.keymap.set("n", "<leader>Dl", function()
  require("workflows.python_debug").launch()
end, { buffer = true, desc = "Debug current Python script" })

local undo = "silent! nunmap <buffer> <leader>Dl"
vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. " | " .. undo) or undo
