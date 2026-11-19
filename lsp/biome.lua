local function launcher(root)
  return vim.fs.find("node_modules/@biomejs/biome/bin/biome", {
    path = root, upward = true, type = "file",
  })[1]
end

return {
  cmd = function(dispatchers, config)
    local biome = assert(launcher(config.root_dir), "Install Biome in the project")
    return vim.lsp.rpc.start({ "bun", "--bun", biome, "lsp-proxy" }, dispatchers, {
      cwd = config.root_dir,
    })
  end,
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  workspace_required = true,
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { "biome.json", "biome.jsonc" })
    if root and vim.fn.executable("bun") == 1 and launcher(root) then
      on_dir(root)
    end
  end,
}
