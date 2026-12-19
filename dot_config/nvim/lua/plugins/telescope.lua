return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  config = function()
    local telescope = require("telescope")
    local actions = require("telescope.actions")

    telescope.setup({
      defaults = {
        prompt_prefix = " 🔍 ",
        selection_caret = " ❯ ",
        path_display = { "truncate" },
        file_ignore_patterns = {
          "%.git/",
          "node_modules/",
          "%.lock",
          "__pycache__/",
          "%.pyc",
          "target/",
          "build/",
          "dist/",
        },
        mappings = {
          i = {
            ["<C-k>"] = actions.move_selection_previous,
            ["<C-j>"] = actions.move_selection_next,
            ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
            ["<Esc>"] = actions.close,
          },
        },
        sorting_strategy = "ascending",
        layout_config = {
          horizontal = {
            prompt_position = "top",
            preview_width = 0.55,
          },
          vertical = {
            mirror = false,
          },
          width = 0.87,
          height = 0.80,
          preview_cutoff = 120,
        },
      },
      pickers = {
        find_files = {
          hidden = false,
        },
        live_grep = {
          -- Uses default layout
        },
        buffers = {
          previewer = false,
          initial_mode = "normal",
        },
      },
    })

    -- Load extensions
    telescope.load_extension("fzf")

    -- Keymaps
    local builtin = require("telescope.builtin")

    -- filters: <C-g> -> glob, <C-o> -> rg type
    local function live_grep(opts)
      opts = opts or {}
      opts.attach_mappings = function(prompt_bufnr, map)
        local function relaunch(extra)
          -- reset_prompt() stores the prefix in the buffer, so strip it properly
          local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)
          local text = picker and picker:_get_prompt() or ""
          require("telescope.actions").close(prompt_bufnr)
          vim.schedule(function()
            local next_opts = vim.tbl_extend("force", opts, extra)
            next_opts.default_text = text ~= "" and text or nil
            live_grep(next_opts)
          end)
        end

        map("i", "<C-g>", function()
          vim.ui.input({ prompt = "rg glob: " }, function(glob)
            if glob and glob ~= "" then
              relaunch({ glob_pattern = glob })
            end
          end)
        end)
        map("i", "<C-o>", function()
          vim.ui.input({ prompt = "rg type: " }, function(t)
            if t and t ~= "" then
              relaunch({ type_filter = t })
            end
          end)
        end)
        return true
      end
      builtin.live_grep(opts)
    end

    vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
    vim.keymap.set("n", "<leader>fg", live_grep, { desc = "Live Grep (C-g glob, C-o type)" })
    vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find Buffers" })
    vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find Help" })
    vim.keymap.set("n", "<leader>fr", builtin.oldfiles, { desc = "Recent Files" })
    vim.keymap.set("n", "<leader>fc", builtin.commands, { desc = "Find Commands" })
    vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Find Keymaps" })
    vim.keymap.set("n", "<leader>fs", builtin.grep_string, { desc = "Grep String" })
    vim.keymap.set("n", "<leader>fd", "<cmd>Telescope git_status<CR>", { desc = "Telescope git status" })
  end,
}
