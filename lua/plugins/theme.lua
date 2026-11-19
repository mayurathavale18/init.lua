vim.pack.add({ "https://github.com/folke/tokyonight.nvim" })

vim.opt.termguicolors = true
vim.opt.cursorline = true
require("tokyonight").setup({
  style = "moon",
  transparent = true,
  styles = { sidebars = "dark", floats = "dark" },
  on_highlights = function(highlights, colors)
    highlights.CursorLine = { bg = colors.bg_highlight }
    highlights.TabLineSel = { fg = colors.blue, bg = colors.bg_highlight, bold = true }
    highlights.NvimTreeNormal = { fg = colors.fg, bg = colors.bg_sidebar }
    highlights.NvimTreeNormalNC = { link = "NvimTreeNormal" }
    highlights.TelescopeNormal = { fg = colors.fg, bg = colors.bg_float }
    highlights.WhichKeyNormal = { fg = colors.fg, bg = colors.bg_float }
  end,
})
vim.cmd.colorscheme("tokyonight-moon")
