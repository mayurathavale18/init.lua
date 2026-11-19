vim.keymap.set("n", "<leader>Dl", function()
  require("workflows.typescript_debug").launch()
end, { buffer = true, desc = "Debug current TypeScript file with Node" })

local undo = "silent! nunmap <buffer> <leader>Dl"
vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. " | " .. undo) or undo
