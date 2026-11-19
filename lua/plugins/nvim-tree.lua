vim.pack.add({ "https://github.com/nvim-tree/nvim-tree.lua" })

require("nvim-tree").setup({
  disable_netrw = false,
  hijack_netrw = false,
  hijack_directories = { enable = false },
  view = { side = "left", width = 30 },
  renderer = {
    icons = { show = { file = false, folder = false } },
  },
})

local tree = require("nvim-tree.api").tree
local function tree_root()
  return vim.fs.root(0, ".git") or vim.fn.getcwd()
end

vim.keymap.set("n", "<leader>ee", function()
  if tree.is_visible() then
    tree.close()
  else
    tree.open({ path = tree_root() })
  end
end, { desc = "Toggle file tree" })

vim.keymap.set("n", "<leader>ef", function()
  local file = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" or file == "" or vim.fn.filereadable(file) ~= 1 then
    vim.notify("Open a file on disk to reveal it in the tree", vim.log.levels.WARN)
    return
  end
  if not tree.is_visible() then
    tree.open({ path = tree_root() })
  end
  tree.find_file({ buf = file, focus = true, update_root = true })
end, { desc = "Reveal current file in tree" })
