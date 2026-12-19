local function add_parser(name, src, filetypes)
  local install_info = src
  if type(src) == "string" then
    install_info = { url = src, branch = "main", queries = "queries" }
  end

  vim.api.nvim_create_autocmd("User", {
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

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)

        if not lang then
          return
        end

        if not vim.tbl_contains(require("nvim-treesitter").get_installed(), lang) then
          return
        end

        vim.treesitter.start(args.buf, lang)
      end,
    })
  end,
}
