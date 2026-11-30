-- =============================================================================
-- FILE: lua/config/plugins/which-key.lua
-- Show available keymaps in a popup while a key sequence is being typed.
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/folke/which-key.nvim
--   > :help which-key.nvim
-- =============================================================================

-- Leader groups ---------------------------------------------------------------

-- Label shown in the popup for each leader prefix. The trailing comment names
-- the file that defines the group's keymaps, so a stale label can be traced to
-- (and deleted with) its source.
local leader_groups = {
   -- Core
   { "<leader>b", group = "buffers" }, -- core/keymaps.lua
   { "<leader>q", group = "quickfix" }, -- core/keymaps.lua
   { "<leader>s", group = "spelling" }, -- core/keymaps.lua
   { "<leader>l", group = "lsp" }, -- lsp/keymaps.lua

   -- Plugins
   { "<leader>c", group = "code" }, -- plugins/nvim-treesitter-textobjects.lua
   { "<leader>f", group = "find" }, -- plugins/fuzzy-finding.lua
   { "<leader>g", group = "git" }, -- plugins/git-blame.lua
   { "<leader>i", group = "images" }, -- plugins/notes/img-clip.lua, plugins/notes/image.lua
   { "<leader>j", group = "jupyter" }, -- plugins/notebook/molten.lua
   { "<leader>m", group = "markdown" }, -- plugins/fuzzy-finding.lua
   { "<leader>o", group = "obsidian" }, -- plugins/notes/obsidian.lua
}

-- Keymaps ---------------------------------------------------------------------

--- Show only buffer-local keymaps, e.g. those set by a filetype plugin or LSP.
-- DECISION: which-key is required at call time, not at the top of the file, so
-- loading this spec does not load the plugin before its VeryLazy event.
local function show_buffer_keymaps() require("which-key").show({ global = false }) end

-- Spec ------------------------------------------------------------------------

return {
   {
      "folke/which-key.nvim",
      event = "VeryLazy", -- load after UI is rendered
      opts = {
         preset = "modern",
         keys = {
            scroll_up = "<C-p>",
            scroll_down = "<C-n>",
         },
         win = {
            height = { min = 4, max = 25 },
         },
         spec = leader_groups,
         icons = {
            -- Between nested keys in the breadcrumb: "<leader> » f » f"
            breadcrumb = "»",
            -- Between a key and its description: "f ➜ Find files"
            separator = "➜",
            -- Before group names, to set them apart from single keymaps
            group = "󰹍 ",
         },
      },
      keys = {
         { "<leader>?", show_buffer_keymaps, desc = "Show buffer keymaps" },
      },
   },
}
