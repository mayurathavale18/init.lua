local dap = require("dap")
local M = {}

local server = vim.fs.joinpath(vim.fn.stdpath("data"), "tools", "js-debug", "src", "dapDebugServer.js")

dap.adapters["pwa-node"] = function(callback, config)
  callback({
    type = "server",
    host = "127.0.0.1",
    port = "${port}",
    executable = {
      command = config.runtimeExecutable,
      args = { server, "${port}", "127.0.0.1" },
    },
  })
end

function M.launch()
  if dap.session() then
    vim.notify("Terminate the active debug session first", vim.log.levels.WARN)
    return
  end

  local file = vim.api.nvim_buf_get_name(0)
  if not file:match("%.([mc]?ts)$") then
    vim.notify("Open a named .ts, .mts, or .cts file to debug with Node", vim.log.levels.WARN)
    return
  end

  local node = vim.fn.exepath("node")
  if node == "" then
    vim.notify("Start Neovim from a shell with your nvm Node on PATH", vim.log.levels.ERROR)
    return
  end
  if vim.fn.filereadable(server) ~= 1 then
    vim.notify("Install standalone js-debug under Neovim's tools/js-debug directory", vim.log.levels.ERROR)
    return
  end
  if vim.bo.modified then
    if vim.fn.confirm("Save the current TypeScript file before debugging?", "&Save\n&Cancel", 2) ~= 1 then
      return
    end
    vim.cmd.write()
  end
  if vim.fn.filereadable(file) ~= 1 then
    vim.notify("Save the TypeScript file before debugging", vim.log.levels.WARN)
    return
  end

  dap.run({
    name = "Debug " .. vim.fs.basename(file) .. " with Node",
    type = "pwa-node",
    request = "launch",
    program = file,
    cwd = vim.fs.root(0, { "package.json", "tsconfig.json" }) or vim.fs.dirname(file),
    runtimeExecutable = node,
    console = "internalConsole",
    skipFiles = { "<node_internals>/**" },
  })
end

return M
