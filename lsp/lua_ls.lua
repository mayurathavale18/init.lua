return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = {
    { ".luarc.json", ".luarc.jsonc", ".luacheckrc", ".stylua.toml", "stylua.toml", "selene.toml", "selene.yml" },
    ".git",
  },
  on_init = function(client)
    local root = client.root_dir
    if not root or vim.fn.filereadable(vim.fs.joinpath(root, "init.lua")) ~= 1
      or vim.fn.filereadable(vim.fs.joinpath(root, "nvim-pack-lock.json")) ~= 1 then
      return
    end

    client.settings = {
      Lua = {
        runtime = {
          version = 'LuaJIT',
          path = { 'lua/?.lua', 'lua/?/init.lua', '?.lua', '?/init.lua' },
        },
        diagnostics = {
          globals = { 'vim' },
        },
        workspace = {
          checkThirdParty = false,
          library = {
            vim.env.VIMRUNTIME,
            '${3rd}/luv/library',
            '${3rd}/busted/library',
          },
        },
        completion = {
          callSnippet = 'Replace',
          autoRequire = false,
        },
        hint = {
          enable = true,
          setType = true,
          arrayIndex = 'Disable',
        },
        telemetry = {
          enable = false,
        },
      },
    }
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
  end,
}
