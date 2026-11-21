vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

local parsers = { "go", "rust", "python", "typescript", "tsx", "json", "toml", "markdown", "markdown_inline", "html", "yaml", "latex", "lua" }

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreeSitterHighlighting", { clear = true }),
  pattern = { "go", "rust", "python", "typescript", "typescriptreact", "json", "toml", "lua" },
  callback = function(event)
    local language = event.match == "typescriptreact" and "tsx" or event.match
    -- Keep the default syntax while the parser is being installed.
    if #vim.api.nvim_get_runtime_file("parser/" .. language .. ".*", false) > 0 then
      vim.treesitter.start(event.buf, language)
    end
  end,
})

if vim.fn.executable("tree-sitter") == 1 then
  require("nvim-treesitter").install(parsers)
end
