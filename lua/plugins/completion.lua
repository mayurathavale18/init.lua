vim.pack.add({
  { src = "https://github.com/saghen/blink.cmp", version = "v1.10.2" },
})

local blink = require("blink.cmp")
blink.setup({
  keymap = {
    preset = "default",
    ["<C-y>"] = { "accept", "fallback" },
    ["<Tab>"] = { "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "fallback" },
  },
  completion = {
    list = { selection = { preselect = true, auto_insert = false } },
  },
  snippets = { preset = "default" },
  sources = { default = { "lsp", "path" } },
  fuzzy = { implementation = "lua" },
  signature = { enabled = true },
  cmdline = { enabled = false },
})

vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })
