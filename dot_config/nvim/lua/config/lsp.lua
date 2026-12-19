vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

vim.lsp.enable({
  "ruff",
  "ty",
  "clangd",
  "tsc",
  "rust_analyzer",
  "lua_ls",
  "bashls",
  "taplo",
  "tinymist",
  "html",
  "cssls",
  "texlab",
  "asm_lsp",
  "arduino_language_server",
})
