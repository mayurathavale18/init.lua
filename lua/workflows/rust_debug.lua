local dap = require("dap")
local M = {}
local building = false

dap.adapters["lldb-dap"] = {
  type = "executable",
  command = "xcrun",
  args = { "lldb-dap" },
}

local function cargo_binaries(output)
  local binaries, seen = {}, {}
  for line in output:gmatch("[^\n]+") do
    local ok, entry = pcall(vim.json.decode, line)
    if ok and type(entry) == "table" and entry.reason == "compiler-artifact"
      and type(entry.executable) == "string"
      and vim.tbl_contains(entry.target.kind, "bin") and not seen[entry.executable] then
      local manifest = entry.manifest_path
      binaries[#binaries + 1] = {
        name = entry.target.name,
        executable = entry.executable,
        cwd = manifest and vim.fs.dirname(manifest),
      }
      seen[entry.executable] = true
    end
  end
  return binaries
end

function M.launch()
  if building or dap.session() then
    vim.notify("Wait for the build or terminate the active debugger first", vim.log.levels.WARN)
    return
  end

  local root = vim.fs.root(0, "Cargo.toml")
  if not root then
    vim.notify("Open a Rust file inside a Cargo project", vim.log.levels.WARN)
    return
  end
  if vim.bo.modified then
    if vim.fn.confirm("Save the current Rust file before debugging?", "&Save\n&Cancel", 2) ~= 1 then
      return
    end
    vim.cmd.write()
  end
  if vim.fn.executable("cargo") ~= 1 or vim.fn.executable("xcrun") ~= 1 then
    vim.notify("Cargo and Apple Command Line Tools are required", vim.log.levels.ERROR)
    return
  end

  building = true
  vim.notify("Building Rust binaries for debugging…")
  local ok, err = pcall(vim.system, { "cargo", "build", "--bins", "--message-format=json-render-diagnostics" },
    { cwd = root, text = true }, function(result)
      vim.schedule(function()
        building = false
        if result.code ~= 0 then
          vim.notify("Cargo build failed:\n" .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
          return
        end

        local function launch(binary)
          if binary and not dap.session() then
            dap.run({
              name = "Debug " .. binary.name,
              type = "lldb-dap",
              request = "launch",
              program = binary.executable,
              cwd = binary.cwd or root,
            })
          end
        end

        local binaries = cargo_binaries(result.stdout or "")
        if #binaries == 0 then
          vim.notify("Cargo did not produce a binary target", vim.log.levels.WARN)
        elseif #binaries == 1 then
          launch(binaries[1])
        else
          vim.ui.select(binaries, {
            prompt = "Rust binary to debug",
            format_item = function(binary) return binary.executable end,
          }, launch)
        end
      end)
    end)
  if not ok then
    building = false
    vim.notify("Could not start Cargo: " .. tostring(err), vim.log.levels.ERROR)
  end
end

return M
