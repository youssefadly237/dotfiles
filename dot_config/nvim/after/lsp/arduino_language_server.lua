-- The board FQBN is hardcoded; all I remember is that shit refused to work
-- with other boards
return {
  cmd = {
    "arduino-language-server",
    "-fqbn",
    "esp32:esp32:nodemcu-32s",
  },
  filetypes = { "ino", "arduino" },
}
