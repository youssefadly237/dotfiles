return {
  settings = {
    ["rust-analyzer"] = {
      diagnostics = {
        enable = true,
        experimental = {
          enable = true,
        },
      },
      check = {
        command = "clippy",
      },
      rustfmt = {
        rangeFormatting = {
          enable = true,
        },
      },
      formatting = {
        enable = true,
      },
    },
  },
}
