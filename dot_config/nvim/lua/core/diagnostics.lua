-- lsp lines
-- Anchor virtual lines to the start line; upstream uses end_lnum
-- ref: #38685, #3870

local orig_virtual_lines = vim.diagnostic.handlers.virtual_lines
local virtual_lines_opts = { overflow = "wrap" }

vim.diagnostic.handlers.virtual_lines = {
  show = function(namespace, bufnr, diagnostics, opts)
    local anchored = {}
    for _, d in ipairs(diagnostics) do
      anchored[#anchored + 1] = vim.tbl_extend("force", d, { end_lnum = d.lnum })
    end
    return orig_virtual_lines.show(namespace, bufnr, anchored, opts)
  end,
  hide = orig_virtual_lines.hide,
}

vim.diagnostic.config({
  update_in_insert = true,
  virtual_text = false,
  virtual_lines = virtual_lines_opts,
})

vim.keymap.set("n", "<leader>l", function()
  if vim.diagnostic.config().virtual_lines then
    vim.diagnostic.config({ virtual_lines = false })
  else
    vim.diagnostic.config({ virtual_lines = virtual_lines_opts })
  end
end, { desc = "Toggle diagnostic virtual lines" })
