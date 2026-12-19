return {
  on_attach = require("config.lsp.util").disable_formatting,
  settings = {
    Lua = {
      indent = {
        style = "space",
        size = 2,
      },
      runtime = {
        version = "LuaJIT",
      },
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
      telemetry = {
        enable = false,
      },
    },
  },
}
