vim.pack.add({ "https://github.com/kdheepak/lazygit.nvim" })

vim.keymap.set("n", "<leader>gg", "<cmd>LazyGitCurrentFile<cr>", {
  desc = "Open LazyGit for current repository",
})
