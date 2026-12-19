local ok, imging = pcall(require, "custom.imging")
if not ok then
  return
end

local o = { buffer = true, silent = true }

vim.keymap.set("n", "+", function()
  imging.zoom(1.25)
end, o)
vim.keymap.set("n", "=", function()
  imging.zoom(1.25)
end, o)
vim.keymap.set("n", "-", function()
  imging.zoom(0.8)
end, o)
vim.keymap.set("n", "0", function()
  imging.reset_zoom()
end, o)
