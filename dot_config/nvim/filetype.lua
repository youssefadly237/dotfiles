-- Filetype detection
vim.filetype.add({
  pattern = {
    [".*%.muttrc"] = "muttrc",
    [".*%.[Pp][Nn][Gg]"] = "image",
    [".*%.[Jj][Pp][Ee]?[Gg]"] = "image",
    [".*%.[Gg][Ii][Ff]"] = "image",
    [".*%.[Ww][Ee][Bb][Pp]"] = "image",
    [".*%.[Bb][Mm][Pp]"] = "image",
  },
  extension = {
    nbcl = "nbcl",
  },
})
