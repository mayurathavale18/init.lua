vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { current_line = true },
})

vim.keymap.set("n", "<leader>dl", vim.diagnostic.setloclist, {
  desc = "Open buffer diagnostics",
})

vim.keymap.set("n", "<leader>dc", "<cmd>lclose<cr>", { desc = "Close diagnostic list" })
vim.keymap.set("n", "<leader>df", function()
  vim.diagnostic.open_float({ scope = "cursor" })
end, { desc = "Show diagnostic at cursor" })
