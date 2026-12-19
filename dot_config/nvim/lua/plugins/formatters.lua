return {
  "nvimtools/none-ls.nvim",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvimtools/none-ls-extras.nvim",
  },
  config = function()
    local null_ls = require("null-ls")
    local formatting = null_ls.builtins.formatting
    local diagnostics = null_ls.builtins.diagnostics

    null_ls.setup({
      sources = {
        -- C/C++
        formatting.clang_format,

        -- Python
        {
          method = null_ls.methods.FORMATTING,
          filetypes = { "python" },
          generator = null_ls.formatter({
            command = "ruff",
            args = { "format", "--stdin-filename", "$FILENAME", "-" },
            to_stdin = true,
          }),
        },

        -- Lua
        formatting.stylua,

        -- JavaScript / TypeScript / Vue / Svelte / Astro / HTML / CSS ...
        require("none-ls.formatting.oxfmt"),
        -- oxfmt filetypes the none-ls-extras builtin does not cover yet
        {
          method = null_ls.methods.FORMATTING,
          filetypes = { "markdown", "json", "jsonc", "yaml", "graphql" },
          generator = null_ls.formatter({
            command = "oxfmt",
            args = { "--stdin-filepath", "$FILENAME" },
            to_stdin = true,
          }),
        },
        require("none-ls.diagnostics.oxlint"),

        -- Markdown
        diagnostics.markdownlint,

        -- SQL (sqlfluff CLI with the Rust core via the [rs] extra)
        formatting.sqlfluff,
        diagnostics.sqlfluff,

        -- Shell
        formatting.shfmt.with({
          filetypes = { "sh", "bash", "zsh", "bats" },
          extra_args = { "-i", "4" },
        }),

        -- TOML
        {
          method = null_ls.methods.FORMATTING,
          filetypes = { "toml" },
          generator = null_ls.formatter({
            command = "taplo",
            args = { "format", "-" },
            to_stdin = true,
          }),
        },

        -- Just
        formatting.just,

        -- Assembly
        formatting.asmfmt,
      },
    })
  end,
}
