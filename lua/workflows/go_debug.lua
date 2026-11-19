local go = require("workflows.go_context")
local dap = require("dap")
local M = {}

dap.adapters.delve = function(callback, config)
  callback({
    type = "server",
    host = "127.0.0.1",
    port = "${port}",
    executable = {
      command = "dlv",
      args = { "dap", "--listen=127.0.0.1:${port}" },
      cwd = config.cwd,
    },
  })
end

function M.nearest_test()
  if dap.session() then
    vim.notify("Terminate the active debug session first", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("dlv") ~= 1 then
    vim.notify("Delve (dlv) is required on PATH", vim.log.levels.ERROR)
    return
  end

  local context = go.current()
  if not context then
    return
  end
  go.nearest_test(context, function(name, err)
    if err then
      vim.notify(err, vim.log.levels.WARN)
      return
    end
    if dap.session() then
      return
    end

    dap.run({
      name = "Debug " .. name,
      type = "delve",
      request = "launch",
      mode = "test",
      program = ".",
      cwd = context.package_dir,
      args = { "-test.run", "^" .. name .. "$" },
    })
  end)
end

return M
