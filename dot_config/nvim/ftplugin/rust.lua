vim.keymap.set("n", "<leader>rs", function()
  local file = vim.api.nvim_buf_get_name(0)
  local cargo = vim.fs.find("Cargo.toml", { path = vim.fs.dirname(file), upward = true })[1]
  if not cargo then
    vim.notify("Rust: no Cargo.toml found", vim.log.levels.WARN)
    return
  end

  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0, name = "rust_analyzer" })) do
    client:stop(true)
  end

  vim.lsp.config("rust_analyzer", {
    settings = {
      ["rust-analyzer"] = {
        linkedProjects = { cargo },
        check = {
          command = "check",
          checkOnSave = false,
        },
      },
    },
  })

  vim.cmd("edit")
end, { buffer = true, desc = "Rust: standalone mode" })
