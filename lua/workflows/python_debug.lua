local dap = require("dap")
local M = {}

local adapter_python = vim.fs.joinpath(vim.fn.stdpath("data"), "tools", "debugpy", "bin", "python")

dap.adapters.python = {
  type = "executable",
  command = adapter_python,
  args = { "-Xfrozen_modules=off", "-m", "debugpy.adapter" },
}

local function project_python(root)
  local python = vim.fs.joinpath(root, ".venv", "bin", "python")
  if vim.fn.executable(python) == 1 then
    return python
  end
  if vim.env.VIRTUAL_ENV then
    python = vim.fs.joinpath(vim.env.VIRTUAL_ENV, "bin", "python")
    if vim.fn.executable(python) == 1 then
      return python
    end
  end
  return vim.fn.exepath("python3")
end

function M.launch()
  if dap.session() then
    vim.notify("Terminate the active debug session first", vim.log.levels.WARN)
    return
  end

  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or not vim.endswith(file, ".py") then
    vim.notify("Open a named Python script to debug", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable(adapter_python) ~= 1 then
    vim.notify("Install debugpy in Neovim's tools/debugpy virtual environment", vim.log.levels.ERROR)
    return
  end

  local root = vim.fs.root(0, { "ty.toml", "pyproject.toml", "setup.cfg", "setup.py" })
    or vim.fs.root(0, ".git") or vim.fs.dirname(file)
  local interpreter = project_python(root)
  if interpreter == "" then
    vim.notify("Python 3 is required to launch the script", vim.log.levels.ERROR)
    return
  end
  if vim.bo.modified then
    if vim.fn.confirm("Save the current Python file before debugging?", "&Save\n&Cancel", 2) ~= 1 then
      return
    end
    vim.cmd.write()
  end
  if vim.fn.filereadable(file) ~= 1 then
    vim.notify("Save the Python script before debugging", vim.log.levels.WARN)
    return
  end

  dap.run({
    name = "Debug " .. vim.fs.basename(file),
    type = "python",
    request = "launch",
    program = file,
    cwd = root,
    python = { interpreter },
    console = "internalConsole",
    justMyCode = true,
  })
end

return M
