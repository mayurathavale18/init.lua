vim.keymap.set("n", "<leader>xl", "<cmd>.lua<cr>", {
  buffer = true, desc = "Run current line as Lua",
})
vim.keymap.set("x", "<leader>xl", ":lua<cr>", {
  buffer = true, desc = "Run selected lines as Lua",
})
vim.keymap.set("n", "<leader>xb", "<cmd>%lua<cr>", {
  buffer = true, desc = "Run buffer as Lua",
})

local undo = "silent! nunmap <buffer> <leader>xl | silent! xunmap <buffer> <leader>xl | silent! nunmap <buffer> <leader>xb"
vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. " | " .. undo) or undo
