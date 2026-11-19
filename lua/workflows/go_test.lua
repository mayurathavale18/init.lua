local go = require("workflows.go_context")

local M = {}
local latest_run = 0
local title = "Go tests"

local function module_path(root)
  for _, line in ipairs(vim.fn.readfile(vim.fs.joinpath(root, "go.mod"))) do
    local name = line:match("^%s*module%s+([^%s]+)")
    if name then
      return (name:gsub('^"(.*)"$', "%1"))
    end
  end
end

local function resolve_file(file, package, context)
  if file:sub(1, 1) == "/" then
    return file
  end

  local module = context.module
  if module and package then
    package = package:match("^%S+")
    if package == module or (package and vim.startswith(package, module .. "/")) then
      local subdir = package:sub(#module + 2)
      local path = vim.fs.normalize(vim.fs.joinpath(context.root, subdir, file))
      if vim.fn.filereadable(path) == 1 then
        return path
      end
    end
  end
  return vim.fs.normalize(vim.fs.joinpath(context.cwd, file))
end

local function failure_items(result, context)
  local items, output, failed, located, seen = {}, {}, {}, {}, {}

  local function collect(line, package)
    local file, lnum, col, message = line:match("^%s*(.-%.go):(%d+):(%d+):%s*(.*)$")
    if not file then
      file, lnum, message = line:match("^%s*(.-%.go):(%d+):%s*(.*)$")
    end
    if file then
      local path = resolve_file(file, package, context)
      if vim.fn.filereadable(path) == 1 then
        local key = table.concat({ path, lnum, col or "1", message }, ":")
        if not seen[key] then
          items[#items + 1] = {
            filename = path, lnum = tonumber(lnum), col = tonumber(col) or 1,
            text = message, type = "E",
          }
          seen[key] = true
        end
        located[package or ""] = true
        return
      end
    end
    if line:match("%S") then
      output[#output + 1] = { text = line, package = package }
    end
  end

  for _, stream in ipairs({ result.stdout or "", result.stderr or "" }) do
    for line in stream:gmatch("[^\r\n]+") do
      local ok, event = pcall(vim.json.decode, line)
      if ok and type(event) == "table" and event.Action then
        local package = event.ImportPath or event.Package
        if package and (event.Action == "fail" or event.Action == "build-fail") then
          failed[package] = true
        end
        for message in (event.Output or ""):gmatch("[^\r\n]+") do
          collect(message, package)
        end
      else
        collect(line)
      end
    end
  end

  for _, entry in ipairs(output) do
    if #items == 0 or not entry.package or (failed[entry.package] and not located[entry.package]) then
      items[#items + 1] = { text = entry.text, valid = 0 }
    end
  end
  if #items == 0 then
    items[1] = { text = "go test exited with status " .. result.code, valid = 0 }
  end
  return items
end

local function execute(context, target, test, run)
  local args = { "go", "test", "-json" }
  if test then
    vim.list_extend(args, { "-run", "^" .. test .. "$" })
  end
  args[#args + 1] = target

  vim.notify("Running Go " .. context.label .. " tests…")
  local ok, err = pcall(vim.system, args, { cwd = context.cwd, text = true }, function(result)
    vim.schedule(function()
      if run ~= latest_run then
        return
      end
      if result.code == 0 then
        local current = vim.fn.getqflist({ id = 0, context = 0 })
        if current.context == "go-test" then
          vim.fn.setqflist({}, "r", { id = current.id, items = {} })
        end
        vim.notify("Go " .. context.label .. " tests passed")
        return
      end

      vim.fn.setqflist({}, " ", {
        title = title,
        context = "go-test",
        items = failure_items(result, context),
      })
      vim.cmd.copen()
      vim.notify("Go " .. context.label .. " tests failed", vim.log.levels.ERROR)
    end)
  end)
  if not ok then
    vim.notify("Could not start go test: " .. tostring(err), vim.log.levels.ERROR)
  end
end

function M.run(scope)
  local project = go.current()
  if not project then
    return
  end

  latest_run = latest_run + 1
  local run = latest_run
  local context = { root = project.root, module = module_path(project.root), label = scope }
  context.cwd = scope == "module" and project.root or project.package_dir
  if scope == "nearest" then
    go.nearest_test(project, function(name, err)
      if run ~= latest_run then
        return
      end
      if not name then
        vim.notify(err, vim.log.levels.WARN)
        return
      end
      context.label = name
      execute(context, ".", name, run)
    end)
  else
    execute(context, scope == "module" and "./..." or ".", nil, run)
  end
end

return M
