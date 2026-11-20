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

vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find help tags" })
vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Find keymaps" })
vim.keymap.set("n", "<leader>fc", builtin.commands, { desc = "Find commands" })
vim.keymap.set("n", "<leader>fr", builtin.resume, { desc = "Resume last picker" })
vim.keymap.set("n", "<leader>f.", builtin.oldfiles, { desc = "Find recent files" })
vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = "Find diagnostics" })

vim.keymap.set("n", "<leader>fw", function()
  builtin.grep_string({ cwd = project_root() })
end, { desc = "Find word in project" })

vim.keymap.set("x", "<leader>fw", function()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), {
    type = vim.fn.mode(),
  })
  builtin.grep_string({
    cwd = project_root(),
    search = table.concat(lines, "\n"),
    additional_args = #lines > 1 and { "--multiline" } or nil,
  })
end, { desc = "Find selection in project" })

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
