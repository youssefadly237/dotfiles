# neovim config

<!-- markdownlint-disable MD013 -->

my random nvim config, assumes master build at the time of commit

go star [lazy.nvim](https://github.com/folke/lazy.nvim), it does the plugin
management.

## what is going on

- [core](./lua/core/) -> options, keymaps, diagnostics
- [plugins](./lua/plugins/) -> lazy specs
- [config](./lua/config/) -> shared setup (LSP defaults)
- [after/lsp](./after/lsp/) -> per-server LSP overrides
- [custom](./lua/custom/) -> my own small scripts

## plugins

- **UI**

  - [catppuccin](https://github.com/catppuccin/nvim)
  - [lualine](https://github.com/nvim-lualine/lualine.nvim)
  - [bufferline](https://github.com/akinsho/bufferline.nvim)
  - [which-key](https://github.com/folke/which-key.nvim)
  - [indent-blankline](https://github.com/lukas-reineke/indent-blankline.nvim)
  - [virt-column](https://github.com/lukas-reineke/virt-column.nvim)
  - [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons)
  - [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua)

- **lsp / completion**

  - [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
  - [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) +
    [cmp-nvim-lsp](https://github.com/hrsh7th/cmp-nvim-lsp),
    [cmp-buffer](https://github.com/hrsh7th/cmp-buffer),
    [cmp-path](https://github.com/hrsh7th/cmp-path),
    [cmp-spell](https://github.com/f3fora/cmp-spell),
    [cmp_luasnip](https://github.com/saadparwaiz1/cmp_luasnip)
  - [LuaSnip](https://github.com/L3MON4D3/LuaSnip) +
    [friendly-snippets](https://github.com/rafamadriz/friendly-snippets)
  - [none-ls](https://github.com/nvimtools/none-ls.nvim) +
    [none-ls-extras](https://github.com/nvimtools/none-ls-extras.nvim)
  - [nvim-navic](https://github.com/SmiteshP/nvim-navic) +
    [aerial](https://github.com/stevearc/aerial.nvim)

- **editing**

  - [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
  - [flash](https://github.com/folke/flash.nvim)
  - [nvim-surround](https://github.com/kylechui/nvim-surround)
  - [nvim-autopairs](https://github.com/windwp/nvim-autopairs)

- **search / git**

  - [telescope](https://github.com/nvim-telescope/telescope.nvim) +
    [telescope-fzf-native](https://github.com/nvim-telescope/telescope-fzf-native.nvim) +
    [plenary](https://github.com/nvim-lua/plenary.nvim)
  - [diffview](https://github.com/sindrets/diffview.nvim)
  - [gitsigns](https://github.com/lewis6991/gitsigns.nvim)
  - [git-conflict](https://github.com/akinsho/git-conflict.nvim)

- **misc**

  - [typst-preview](https://github.com/chomosuke/typst-preview.nvim)
  - [undotree](https://github.com/mbbill/undotree)
  - [nvim-fundo](https://github.com/kevinhwang91/nvim-fundo) +
    [promise-async](https://github.com/kevinhwang91/promise-async)
  - [cord](https://github.com/vyfor/cord.nvim)
  - [glyf](https://github.com/youssefadly237/glyf.nvim)

## lsp, fmt, lint

<!-- I used to use Mason but I still need the bins and it is just weird so manual
is just easier guess -->

### LSP servers

- `ruff`, `ty`
- `clangd`
- `tsc`
- `rust_analyzer`
- `lua_ls`
- `bashls`
- `taplo`
- `tinymist`
- `html`, `cssls`
- `texlab`
- `asm_lsp`
- `arduino_language_server`

### Formatters / linters (none-ls)

- `clang-format`
- `ruff`
- `stylua`
- `oxfmt`
- `oxlint`
- `markdownlint`
- `sqlfluff`
- `shfmt`
- `taplo`
- `just`
- `asmfmt`
- `latexindent`

### install cheat

```bash
# python
uv tool install ruff ty

# sql
uv tool install 'sqlfluff[rs]'

# JS TS MD JSON HTML CSS hoga boga w trabizat blayardo w ping
# MD: markdownlint diagnoses oxfmt formats
npm i -g oxfmt oxlint
npm i -g typescript@next
npm i -g vscode-langservers-extracted

# toml
cargo install taplo-cli

# tinymist & typst
cargo install --git https://github.com/Myriad-Dreamin/tinymist --locked tinymist-cli
cargo install typst-cli

# lua
cargo install stylua

# bash
npm i -g bash-language-server

# shfmt
go install mvdan.cc/sh/v3/cmd/shfmt@latest

# just
cargo install just

# asm (TODO: failing on something OpenSSL)
cargo install asm-lsp

# asmfmt
go install github.com/klauspost/asmfmt/cmd/asmfmt@latest

# arduino (that shit is bad I beg you not)
go install github.com/arduino/arduino-language-server@latest
```
