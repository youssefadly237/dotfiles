local group = vim.api.nvim_create_augroup("TreesitterConfig", { clear = true })

local function add_parser(name, src, filetypes)
  local install_info = src
  if type(src) == "string" then
    install_info = { url = src, queries = "queries" }
  end

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "TSUpdate",
    callback = function()
      require("nvim-treesitter.parsers")[name] = { install_info = install_info }
    end,
  })

  if filetypes then
    vim.treesitter.language.register(name, filetypes)
  end
end

return {
  "nvim-treesitter/nvim-treesitter",

  lazy = false,
  build = ":TSUpdate",

  config = function()
    -- unsupported parsers
    add_parser("muttrc", "https://github.com/neomutt/tree-sitter-muttrc")

    -- ensure the parsers this config uses are present (async, no-op if installed)
    require("nvim-treesitter").install({
      "bash",
      "c",
      "cpp",
      "css",
      "html",
      "javascript",
      "json",
      "kotlin",
      "latex",
      "lua",
      "markdown",
      "markdown_inline",
      "muttrc",
      "python",
      "rust",
      "sql",
      "toml",
      "tsx",
      "typescript",
      "typst",
      "vim",
      "vimdoc",
      "yaml",
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)

        if not lang then
          return
        end

        if not vim.tbl_contains(require("nvim-treesitter").get_installed(), lang) then
          return
        end

        pcall(vim.treesitter.start, args.buf, lang)
      end,
    })
  end,
}
