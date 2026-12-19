local ffi = require("ffi")

---@class nvim_winsize_t
---@field row integer
---@field col integer
---@field xpixel integer
---@field ypixel integer

pcall(
  ffi.cdef,
  [[
typedef struct { unsigned short row, col, xpixel, ypixel; } nvim_winsize_t;
int ioctl(int fd, unsigned long req, void *argp);
]]
)

local M = {}

-- Linux value; on other systems the ioctl fails and the fallback cell size is used.
local TIOCGWINSZ = 0x5413
local FALLBACK_W, FALLBACK_H = 8, 16

local CHROME = {
  number = false,
  relativenumber = false,
  signcolumn = "no",
  statuscolumn = "",
  cursorline = false,
}

local in_tmux = (vim.env.TMUX or "") ~= ""
local cell = { w = FALLBACK_W, h = FALLBACK_H }
local state = nil
local next_id = 0x5A000000

local function new_id()
  next_id = next_id + 1
  return next_id
end

local function refresh_cell_size()
  local ws = ffi.new("nvim_winsize_t") --[[@as nvim_winsize_t]]
  for fd = 0, 2 do
    if ffi.C.ioctl(fd, TIOCGWINSZ, ws) == 0 and ws.col > 0 and ws.row > 0 and ws.xpixel > 0 and ws.ypixel > 0 then
      cell.w, cell.h = ws.xpixel / ws.col, ws.ypixel / ws.row
      return
    end
  end
  cell.w, cell.h = FALLBACK_W, FALLBACK_H
end

refresh_cell_size()

-- tmux only forwards graphics wrapped in a DCS passthrough with every ESC doubled
-- (requires `set -g allow-passthrough on`).
local function wrap(s)
  if not in_tmux then
    return s
  end
  return "\027Ptmux;" .. (s:gsub("\027", "\027\027")) .. "\027\\"
end

-- The image is drawn by the outer terminal, so inside tmux its coordinates
-- must include the pane's offset within the terminal.
local function pane_offset()
  if not in_tmux then
    return 0, 0
  end
  local args = { "tmux", "display-message", "-p" }
  if vim.env.TMUX_PANE then
    vim.list_extend(args, { "-t", vim.env.TMUX_PANE })
  end
  table.insert(args, "#{pane_top},#{pane_left}")

  local res = vim.system(args, { text = true }):wait(500)
  local top, left = (res.stdout or ""):match("(%d+),(%d+)")
  return tonumber(top) or 0, tonumber(left) or 0
end

local function seq(control, payload)
  local fields = {}
  for k, v in pairs(control) do
    table.insert(fields, k .. "=" .. v)
  end
  local body = table.concat(fields, ",")
  if payload then
    body = body .. ";" .. payload
  end
  return "\027_G" .. body .. "\027\\"
end

local function send(s)
  vim.api.nvim_ui_send(wrap(s))
end

local function transmit(id, data)
  local chunk_size = 4096
  local b64 = vim.base64.encode(data)

  for pos = 1, #b64, chunk_size do
    local last = pos + chunk_size > #b64
    local control = { m = last and "0" or "1" }
    if pos == 1 then
      control.f = "100"
      control.a = "t"
      control.t = "d"
      control.i = id
      control.q = "2"
    end
    send(seq(control, b64:sub(pos, pos + chunk_size - 1)))
  end
end

local function place(img_id, placement_id, opts)
  local top, left = pane_offset()
  local move = string.format("\027[%d;%dH", opts.row + top, opts.col + left)
  local control = {
    a = "p",
    i = img_id,
    p = placement_id,
    c = opts.width,
    r = opts.height,
    C = "1",
    q = "2",
  }
  send("\0277\027[?25l" .. move .. seq(control) .. "\0278\027[?25h")
end

local function delete(img_id)
  send(seq({ a = "d", d = "I", i = img_id, q = "2" }))
end

local function png_dims(data)
  if #data < 24 or data:sub(1, 4) ~= "\x89PNG" then
    return nil, nil
  end
  local b = { data:byte(17, 24) }
  local function u32(i)
    return ((b[i] * 256 + b[i + 1]) * 256 + b[i + 2]) * 256 + b[i + 3]
  end
  return u32(1), u32(5)
end

local function hide_chrome(win)
  local saved = {}
  for opt, value in pairs(CHROME) do
    saved[opt] = vim.wo[win][opt]
    vim.wo[win][opt] = value
  end
  return saved
end

local function restore_chrome(win, saved)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  for opt, value in pairs(saved) do
    vim.wo[win][opt] = value
  end
end

local function metrics(win, px_w, px_h)
  local win_w = vim.api.nvim_win_get_width(win)
  local win_h = vim.api.nvim_win_get_height(win)
  local cells_w = px_w / cell.w
  local cells_h = px_h / cell.h
  local fill = math.min(win_w / cells_w, win_h / cells_h)
  return {
    win_w = win_w,
    win_h = win_h,
    cells_w = cells_w,
    cells_h = cells_h,
    fill = fill,
    base = math.min(fill, 1),
  }
end

local function layout(win, px_w, px_h, zoom)
  local m = metrics(win, px_w, px_h)
  local pos = vim.api.nvim_win_get_position(win)

  local scale = math.min(m.base * zoom, m.fill)
  local w = math.max(1, math.floor(m.cells_w * scale))
  local h = math.max(1, math.floor(m.cells_h * scale))

  return {
    row = pos[1] + 1 + math.floor((m.win_h - h) / 2),
    col = pos[2] + 1 + math.floor((m.win_w - w) / 2),
    width = w,
    height = h,
  }
end

local function replace()
  if state and vim.api.nvim_win_is_valid(state.win) then
    place(state.img_id, state.placement_id, layout(state.win, state.px_w, state.px_h, state.zoom))
  end
end

local function clear()
  if not state then
    return
  end
  delete(state.img_id)
  restore_chrome(state.win, state.saved)
  state = nil
end

function M.zoom(factor)
  if not state then
    return
  end
  local m = metrics(state.win, state.px_w, state.px_h)
  state.zoom = math.max(0.05, math.min(state.zoom * factor, m.fill / m.base))
  replace()
end

function M.reset_zoom()
  if state then
    state.zoom = 1
    replace()
  end
end

local function read_image(path)
  local ok, data = pcall(vim.fn.readblob, path)
  if not ok then
    return
  end

  if data:sub(1, 4) == "\x89PNG" then
    return data
  end

  -- Kitty graphics takes PNG or raw pixels; decode everything else.
  local res = vim.system({ "magick", path, "png:-" }, { text = false }):wait()
  if res.code ~= 0 or not res.stdout or res.stdout == "" then
    vim.notify("Could not decode image: " .. path, vim.log.levels.WARN)
    return
  end
  return res.stdout
end

local function show_image(buf, win)
  local path = vim.api.nvim_buf_get_name(buf)
  local data = read_image(path)
  if not data then
    return
  end

  local px_w, px_h = png_dims(data)
  if not px_w then
    return
  end

  clear()

  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {})
  vim.bo[buf].modifiable = false

  state = {
    win = win,
    px_w = px_w,
    px_h = px_h,
    zoom = 1,
    img_id = new_id(),
    placement_id = new_id(),
    saved = hide_chrome(win),
  }

  transmit(state.img_id, data)
  replace()
end

local group = vim.api.nvim_create_augroup("ImageViewer", { clear = true })

local image_extensions = {
  png = true,
  jpg = true,
  jpeg = true,
  gif = true,
  webp = true,
  bmp = true,
}

local function is_image(buf)
  local ext = vim.api.nvim_buf_get_name(buf):match("%.([^./]+)$")
  return ext ~= nil and image_extensions[ext:lower()] == true
end

vim.api.nvim_create_autocmd("BufEnter", {
  group = group,
  pattern = "*",
  callback = function(ev)
    if is_image(ev.buf) then
      show_image(ev.buf, vim.api.nvim_get_current_win())
    end
  end,
})

vim.api.nvim_create_autocmd("BufLeave", {
  group = group,
  pattern = "*",
  callback = function(ev)
    if is_image(ev.buf) then
      clear()
    end
  end,
})

vim.api.nvim_create_autocmd({ "VimResized", "WinResized", "FocusGained" }, {
  group = group,
  callback = function()
    refresh_cell_size()
    replace()
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = group,
  callback = clear,
})

return M
