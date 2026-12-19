return {
  "neovim/nvim-lspconfig",
  version = false,
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "hrsh7th/cmp-nvim-lsp", -- Needed to bridge LSP and nvim-cmp
  },
  config = function()
    require("config.lsp")
  end,
}
