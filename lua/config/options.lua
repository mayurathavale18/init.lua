-- Set the leader before defining any mappings that use it.
vim.g.mapleader = " "

-- Store undo history across editing sessions.
vim.opt.undofile = true

-- Use the system clipboard explicitly through the + register.
vim.opt.clipboard = ""

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Use four-space editing indents by default and preserve eight-column hard tabs.
vim.opt.tabstop = 8
vim.opt.shiftwidth = 4
vim.opt.softtabstop = -1
vim.opt.expandtab = true

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("IndentDefaults", { clear = true }),
  pattern = { "typescript", "typescriptreact", "json", "jsonc", "toml" },
  callback = function(event)
    vim.bo[event.buf].shiftwidth = 2
    vim.bo[event.buf].softtabstop = -1
    vim.bo[event.buf].expandtab = true
  end,
})
