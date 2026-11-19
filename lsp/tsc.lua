local function compiler(root)
  local manifest = vim.fs.find("node_modules/typescript/package.json", {
    path = root, upward = true, type = "file",
  })[1]
  if not manifest then
    return
  end
  local ok, package = pcall(vim.json.decode, table.concat(vim.fn.readfile(manifest), "\n"))
  if not ok or type(package) ~= "table" or type(package.version) ~= "string" then
    return
  end
  local version = vim.version.parse(package.version)
  if version and version.major >= 7 then
    return vim.fs.joinpath(vim.fs.dirname(manifest), "bin", "tsc")
  end
end

return {
  cmd = function(dispatchers, config)
    local launcher = assert(compiler(config.root_dir), "Install TypeScript 7 in the project")
    return vim.lsp.rpc.start({ "bun", "--bun", launcher, "--lsp", "--stdio" }, dispatchers, {
      cwd = config.root_dir,
    })
  end,
  filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
  workspace_required = true,
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json", "package.json" })
    local deno = vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" })
    if root and (not deno or #deno < #root) and vim.fn.executable("bun") == 1 and compiler(root) then
      on_dir(root)
    end
  end,
}
