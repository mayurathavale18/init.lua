local M = {}

function M.current()
  local buf = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(buf)
  local root = vim.fs.root(buf, "go.mod")
  if path == "" or not root then
    vim.notify("Open a Go file inside a module first", vim.log.levels.WARN)
    return
  end
  if vim.bo[buf].modified then
    if vim.fn.confirm("Save the current Go file before running tests?", "&Save\n&Cancel", 2) ~= 1 then
      return
    end
    vim.cmd.write()
  end

  return { buf = buf, path = path, root = root, package_dir = vim.fs.dirname(path) }
end

function M.nearest_test(context, callback)
  local buf = context.buf
  local client = vim.lsp.get_clients({ bufnr = buf, name = "gopls", method = "textDocument/documentSymbol" })[1]
  if not client or not vim.endswith(context.path, "_test.go") then
    callback(nil, "Nearest test requires a Go test file with gopls attached")
    return
  end

  local cursor = vim.api.nvim_win_get_cursor(0)
  local line = cursor[1] - 1
  local function find_test(symbols)
    for _, symbol in ipairs(symbols) do
      local range = symbol.range or (symbol.location and symbol.location.range)
      local name = symbol.name
      if range and symbol.kind == vim.lsp.protocol.SymbolKind.Function
        and (name == "Test" or name:match("^Test[^%l][%w_]*$")) and name ~= "TestMain"
        and line >= range.start.line
        and (line < range["end"].line or (line == range["end"].line and range["end"].character > 0)) then
        return name
      end
    end
  end

  local sent = client:request("textDocument/documentSymbol", {
    textDocument = { uri = vim.uri_from_bufnr(buf) },
  }, function(err, symbols)
    local name = not err and find_test(symbols or {})
    if name then
      callback(name)
    else
      callback(nil, err and ("Could not find test: " .. err.message) or "Place the cursor inside a Test function")
    end
  end, buf)
  if not sent then
    callback(nil, "Could not request Go test symbols")
  end
end

return M
