local dap = require("dap")
local M = {}

function M.launch()
    if dap.session() then
        vim.notify("Terminate the active debug session first", vim.log.levels.WARN)
        return
    end
    local bufnr = vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(bufnr)
    if file == "" then
        vim.notify("Open a C file to choose a project executable", vim.log.levels.WARN)
        return
    end
    if vim.bo[bufnr].modified then
        vim.notify("Save your changes and rebuild the executable before debugging", vim.log.levels.WARN)
        return
    end
    local root = vim.fs.root(bufnr, { "compile_commands.json", "compile_flags.txt", "Makefile", "CMakeLists.txt", ".git" })
        or vim.fs.dirname(file)
    vim.ui.input({ prompt = "C executable (build with -g first): ", default = root .. "/", completion = "file" }, function(input)
        if not input or input == "" or dap.session() then
            return
        end
        local path = vim.fs.normalize(input)
        if not vim.startswith(path, "/") then
            path = vim.fs.joinpath(root, path)
        end
        if vim.fn.executable(path) ~= 1 or vim.fn.isdirectory(path) == 1 then
            vim.notify("No executable at " .. path, vim.log.levels.ERROR)
            return
        end
        dap.run({
            name = "Debug " .. vim.fs.basename(path),
            type = "lldb-dap",
            request = "launch",
            program = path,
            cwd = root,
        })
    end)
end

return M
