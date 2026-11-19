vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  { src = "https://github.com/nvim-telescope/telescope.nvim", version = "v0.2.1" },
})

local telescope = require("telescope")
local builtin = require("telescope.builtin")

telescope.setup({})

local function project_root()
  return vim.fs.root(0, ".git") or vim.fn.getcwd()
end

vim.keymap.set("n", "<leader>ff", function()
  builtin.find_files({ cwd = project_root() })
end, { desc = "Find project files" })

vim.keymap.set("n", "<leader>fg", function()
  builtin.live_grep({ cwd = project_root() })
end, { desc = "Search project text" })

vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find open buffers" })

vim.keymap.set("n", "<leader>ft", function()
  local actions = require("telescope.actions")
  local state = require("telescope.actions.state")
  local opts = {}
  require("telescope.pickers").new(opts, {
    prompt_title = "TokyoNight themes",
    finder = require("telescope.finders").new_table({
      results = { "Moon", "Night", "Storm" },
    }),
    sorter = require("telescope.config").values.generic_sorter(opts),
    attach_mappings = function(prompt_buf)
      actions.select_default:replace(function()
        local entry = state.get_selected_entry()
        actions.close(prompt_buf)
        if entry then
          vim.cmd.colorscheme("tokyonight-" .. entry.value:lower())
        end
      end)
      return true
    end,
  }):find()
end, { desc = "Choose TokyoNight theme" })
