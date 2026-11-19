return {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  settings = {
    ["rust-analyzer"] = {
      checkOnSave = true,
      check = { command = "clippy" },
    },
  },
  root_markers = { "Cargo.toml", "rust-project.json" },
}
