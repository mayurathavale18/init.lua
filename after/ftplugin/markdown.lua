vim.keymap.set("n", "<leader>mt", "<cmd>RenderMarkdown buf_toggle<cr>", {
  buffer = true, desc = "Toggle Markdown rendering",
})
vim.keymap.set("n", "<leader>mp", "<cmd>RenderMarkdown preview<cr>", {
  buffer = true, desc = "Open Markdown preview",
})

local undo = "silent! nunmap <buffer> <leader>mt | silent! nunmap <buffer> <leader>mp"
vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. " | " .. undo) or undo
