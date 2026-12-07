-- =============================================================================
-- FILE: lua/config/plugins/fuzzy-finding.lua
-- Fuzzy finder and file search.
--
-- telescope.nvim and fff.nvim are declared as independent specs so that
-- telescope fully initialises before fff patches its picker internals.
--
-- DOCUMENTATION:
--  > Github : https://github.com/nvim-telescope/telescope.nvim
--  > Github : https://github.com/dmtrKovalenko/fff.nvim
--  > :help telescope
--  > :help telescope.builtin
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Telescope
-- ---------------------------------------------------------------------------
local telescope_spec = {
   "nvim-telescope/telescope.nvim",
   dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      { "nvim-telescope/telescope-ui-select.nvim" },
      { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
      { "crispgm/telescope-heading.nvim" },
   },
   event = "VimEnter",
   config = function()
      local telescope = require("telescope")
      local themes = require("telescope.themes")
      local actions = require("telescope.actions")
      local builtin = require("telescope.builtin")

      telescope.setup({
         extensions = {
            ["ui-select"] = { themes.get_dropdown() },
         },
      })

      pcall(telescope.load_extension, "fzf")
      pcall(telescope.load_extension, "ui-select")
      pcall(telescope.load_extension, "heading")

      -- Wraps a picker so <CR> opens the selection in a vertical split
      local function open_vertical(picker_fn)
         return function()
            picker_fn({
               attach_mappings = function(_, map)
                  map("i", "<CR>", actions.select_vertical)
                  map("n", "<CR>", actions.select_vertical)
                  return true
               end,
            })
         end
      end

      local function find_lazy_plugin_files()
         local lazy_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy")
         builtin.find_files({ cwd = lazy_dir })
      end

      local function find_all_files() builtin.find_files({ no_ignore = true, hidden = true }) end

      local map = vim.keymap.set
      map("n", "<leader>fh", open_vertical(builtin.help_tags), {
         desc = "Find Help",
      })
      map("n", "<leader>fm", open_vertical(builtin.man_pages), {
         desc = "Find Man-Pages",
      })
      map("n", "<leader>fk", builtin.keymaps, { desc = "Find Keymaps" })
      map("n", "<leader>fd", builtin.diagnostics, {
         desc = "Find Diagnostics",
      })
      map("n", "<leader>fb", builtin.buffers, { desc = "Find Buffers" })
      map("n", "<leader>ft", builtin.treesitter, {
         desc = "Find Treesitter Objects",
      })
      map("n", "<leader>fr", builtin.resume, { desc = "Resume Search" })
      map("n", "<leader>fz", builtin.current_buffer_fuzzy_find, {
         desc = "Fuzzy Find in Buffer",
      })
      map("n", "<leader>fL", find_lazy_plugin_files, {
         desc = "Find Lazy Plugin Files",
      })
      map("n", "<leader>fF", find_all_files, {
         desc = "Find All Files (incl. ignored)",
      })
      map("n", "<leader>mh", "<cmd>Telescope heading<CR>", {
         desc = "[M]arkdown [H]eadings",
      })
   end,
}

-- ---------------------------------------------------------------------------
-- fff.nvim
-- ---------------------------------------------------------------------------
local fff_spec = {
   "dmtrKovalenko/fff.nvim",
   dependencies = { "nvim-telescope/telescope.nvim" },
   build = function() require("fff.download").download_or_build_binary() end,
   lazy = false,
   opts = {
      debug = { enabled = true, show_scores = true },
   },
   config = function(_, opts)
      local fff = require("fff")
      fff.setup(opts)

      local function find_dotfiles() fff.find_files_in_dir("~/dotfiles") end

      local function grep_current_word() fff.live_grep({ query = vim.fn.expand("<cword>") }) end

      local map = vim.keymap.set
      map("n", "<leader>ff", fff.find_files, { desc = "FFFind files" })
      map("n", "<leader>fc", find_dotfiles, { desc = "FFFind Config Files" })
      map("n", "<leader>fg", fff.live_grep, { desc = "FFFind live grep" })
      map("n", "<leader>fw", grep_current_word, {
         desc = "FFFind current word",
      })
   end,
}

return { telescope_spec, fff_spec }
