vim.pack.add({ "https://github.com/folke/which-key.nvim" })

local which_key = require("which-key")
which_key.setup({})
which_key.add({
  { "<leader>b", group = "Buffers" },
  { "<leader>c", group = "Code" },
  { "<leader>d", group = "Diagnostics" },
  { "<leader>e", group = "Explorer" },
  { "<leader>D", group = "Debug" },
  { "<leader>f", group = "Find" },
  { "<leader>g", group = "Git" },
  { "<leader>m", group = "Markdown" },
  { "<leader>q", group = "Quickfix" },
  { "<leader>t", group = "Tests" },
  { "<leader>T", group = "Tabs" },
  { "<leader>w", group = "Windows" },
  { "<leader>x", group = "Execute Lua", mode = { "n", "x" } },
})
