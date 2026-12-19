local function get_local_ip()
  local output = vim.fn.system("ip route get 1.1.1.1")

  if vim.v.shell_error ~= 0 then
    return "127.0.0.1"
  end

  return output:match("src%s+(%S+)") or "127.0.0.1"
end

local function get_main_file(path_of_buffer)
  local root = vim.fs.root(path_of_buffer, "tinymist.lock")
  if not root then
    return path_of_buffer
  end

  local f = io.open(root .. "/tinymist.lock", "r")
  if not f then
    return path_of_buffer
  end
  local lock = f:read("*a")
  f:close()

  local main = lock:match('main%s*=%s*"file:(.-)"')
  if not main then
    return path_of_buffer
  end

  return vim.fs.normalize(root .. "/" .. main)
end

return {
  {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    version = "1.*",
    opts = function()
      return {
        debug = false,
        host = vim.env.TYPST_PREVIEW_HOST or get_local_ip(),
        port = 11612,

        dependencies_bin = {
          tinymist = "tinymist",
        },
        extra_args = { "--refresh-style", "on-type" },

        get_main_file = get_main_file,
      }
    end,
  },
}
