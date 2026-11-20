vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

local gitsigns = require("gitsigns")
gitsigns.setup({
  on_attach = function(bufnr)
    local function map_hunk(key, direction, description)
      vim.keymap.set("n", key, function()
        if vim.wo.diff then
          vim.cmd.normal({ key, bang = true })
        else
          gitsigns.nav_hunk(direction)
        end
      end, { buffer = bufnr, desc = description })
    end

    map_hunk("]c", "next", "Next Git hunk")
    map_hunk("[c", "prev", "Previous Git hunk")

    vim.keymap.set("x", "<leader>gs", function()
      local first, last = vim.fn.line("v"), vim.fn.line(".")
      gitsigns.stage_hunk({ math.min(first, last), math.max(first, last) })
    end, { buffer = bufnr, desc = "Stage or unstage selected lines" })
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
