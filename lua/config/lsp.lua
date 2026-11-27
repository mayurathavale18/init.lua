local telescope = require("telescope.builtin")

local formatters = {
    gopls = true,
    ruff = true,
    biome = true,
    rust_analyzer = true,
    lua_ls = true,
    clangd = true,
}

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client then
            return
        end

        local function map(method, mode, lhs, rhs, desc)
            if client:supports_method(method, event.buf) then
                vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
            end
        end

        map("textDocument/definition", "n", "gd", vim.lsp.buf.definition, "Go to definition")
        map("textDocument/definition", "n", "<leader>cd", vim.lsp.buf.definition, "Go to definition")
        map("textDocument/references", "n", "<leader>cr", function()
            telescope.lsp_references({ jump_type = "never" })
        end, "Find references")
        map("textDocument/rename", "n", "<leader>cn", vim.lsp.buf.rename, "Rename symbol")
        map("textDocument/codeAction", { "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code actions")
        map("textDocument/documentSymbol", "n", "<leader>cs", telescope.lsp_document_symbols, "Find document symbols")

        if formatters[client.name] then
            vim.keymap.set("n", "<leader>cf", function()
                vim.lsp.buf.format({ bufnr = event.buf, name = client.name })
            end, { buffer = event.buf, desc = "Format buffer" })
        end
    end,
})

vim.lsp.enable({ "gopls", "rust_analyzer", "ty", "tsc", "ruff", "biome", "lua_ls", "clangd" })
