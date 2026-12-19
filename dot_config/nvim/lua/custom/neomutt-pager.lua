local aug = vim.api.nvim_create_augroup("neomutt_pager", { clear = true })

-- fr I have never used the default, I don't even know what they are
-- and they are getting in the way of <leader>q
vim.g.no_mail_maps = true

local is_mutt_pager = function()
  return vim.fn.expand("%:t"):match("^neomutt%-") ~= nil
end

local looks_like_diff = function()
  for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, 40, false)) do
    if
      line:match("^diff %-%-git")
      or line:match("^diff %-ru")
      or line:match("^@@")
      or line:match("^Index:")
      or line:match("^%-%-%- ")
      or line:match("^%+%+%+ ")
    then
      return true
    end
  end
  return false
end

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "mail", "diff" },
  callback = function()
    if not is_mutt_pager() then
      return
    end
    if vim.bo.filetype == "mail" and looks_like_diff() then
      vim.bo.filetype = "diff"
      return
    end

    -- Read-only pager: no swapfile/modelines (email is untrusted input).
    vim.bo.swapfile = false
    vim.bo.modeline = false
  end,
})
