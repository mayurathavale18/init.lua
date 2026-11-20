vim.pack.add({ "https://github.com/nvim-mini/mini.statusline" })

vim.opt.laststatus = 3
vim.opt.showmode = false
require("mini.statusline").setup({ use_icons = false })
