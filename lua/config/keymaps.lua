local function close_buffer()
  local current = vim.api.nvim_get_current_buf()
  if vim.bo[current].modified then
    vim.notify("Save or explicitly discard changes before closing the buffer", vim.log.levels.WARN)
    return
  end
  if vim.bo[current].buftype ~= "" then
    vim.notify("Buffer close is available for regular editing buffers", vim.log.levels.WARN)
    return
  end

  local replacement = vim.fn.bufnr("#")
  if replacement == current or vim.fn.buflisted(replacement) == 0 then
    replacement = vim.iter(vim.fn.getbufinfo({ buflisted = 1 })):find(function(info)
      return info.bufnr ~= current
    end)
    replacement = replacement and replacement.bufnr or vim.api.nvim_create_buf(true, false)
  end

  for _, win in ipairs(vim.fn.win_findbuf(current)) do
    vim.api.nvim_win_set_buf(win, replacement)
  end
  if vim.api.nvim_buf_is_valid(current) then
    vim.cmd.bdelete({ args = { tostring(current) } })
  end
end

vim.keymap.set("n", "<leader>bn", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>bd", close_buffer, { desc = "Close buffer, keep splits" })

vim.keymap.set("n", "<leader>ws", "<cmd>split<cr>", { desc = "Split horizontally" })
vim.keymap.set("n", "<leader>wv", "<cmd>vsplit<cr>", { desc = "Split vertically" })
vim.keymap.set("n", "<leader>wc", "<cmd>close<cr>", { desc = "Close split" })
vim.keymap.set("n", "<leader>w=", "<C-w>=", { desc = "Equalize splits" })
vim.keymap.set("n", "<leader>wh", "<C-w>h", { desc = "Focus window left" })
vim.keymap.set("n", "<leader>wj", "<C-w>j", { desc = "Focus window below" })
vim.keymap.set("n", "<leader>wk", "<C-w>k", { desc = "Focus window above" })
vim.keymap.set("n", "<leader>wl", "<C-w>l", { desc = "Focus window right" })

vim.keymap.set("n", "<leader>qo", "<cmd>copen<cr>", { desc = "Open quickfix" })
vim.keymap.set("n", "<leader>qc", "<cmd>cclose<cr>", { desc = "Close quickfix" })

vim.keymap.set("n", "<leader>To", "<cmd>tabnew<cr>", { desc = "Open tab page" })
vim.keymap.set("n", "<leader>Tc", "<cmd>tabclose<cr>", { desc = "Close tab page" })
vim.keymap.set("n", "<leader>Tn", "<cmd>tabnext<cr>", { desc = "Next tab page" })
vim.keymap.set("n", "<leader>Tp", "<cmd>tabprevious<cr>", { desc = "Previous tab page" })
vim.keymap.set("n", "<leader>Th", "<cmd>tabmove -1<cr>", { desc = "Move tab page left" })
vim.keymap.set("n", "<leader>Tl", "<cmd>tabmove +1<cr>", { desc = "Move tab page right" })
