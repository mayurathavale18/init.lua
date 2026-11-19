vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

local gitsigns = require("gitsigns")
gitsigns.setup({
  on_attach = function(bufnr)
    vim.keymap.set("n", "<leader>gd", gitsigns.preview_hunk, {
      buffer = bufnr, desc = "Preview Git hunk",
    })
    vim.keymap.set("n", "<leader>gs", gitsigns.stage_hunk, {
      buffer = bufnr, desc = "Stage or unstage Git hunk",
    })
    vim.keymap.set("n", "<leader>gb", function()
      gitsigns.blame_line({ full = true })
    end, { buffer = bufnr, desc = "Show Git blame for line" })
  end,
})
