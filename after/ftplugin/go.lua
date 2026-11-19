local function map(key, scope, description)
  vim.keymap.set("n", "<leader>t" .. key, function()
    require("workflows.go_test").run(scope)
  end, { buffer = true, desc = description })
end

map("n", "nearest", "Run nearest Go test")
map("p", "package", "Run Go package tests")
map("a", "module", "Run Go module tests")

vim.keymap.set("n", "<leader>td", function()
  require("workflows.go_debug").nearest_test()
end, { buffer = true, desc = "Debug nearest Go test" })

local undo = "silent! nunmap <buffer> <leader>tn | silent! nunmap <buffer> <leader>tp | silent! nunmap <buffer> <leader>ta | silent! nunmap <buffer> <leader>td"
vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. " | " .. undo) or undo
