-- =============================================================================
-- FILE: lua/config/plugins/snacks.lua
-- Collection of 20+ small quality-of-life plugins (like mini.nvim)
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/folke/snacks.nvim
--
-- =============================================================================

return {
   {
      "folke/snacks.nvim",
      priority = 1000, -- high priority (load before other plugins)
      lazy = false, -- load immediately

      -- DECISION: snacks only turns on modules named in opts (a listed module
      -- gets enabled = true). Unlisted modules stay off, so writing
      -- `{ enabled = false }` for them is a no-op. Several snacks modules
      -- (bufdelete, git, keymap, util, win, ...) are plain libraries with no
      -- enabled switch at all.
      --
      -- Not used because another plugin covers it:
      --   dim      -> theme.lua (catppuccin)   explorer -> oil.nvim
      --   image    -> image.nvim               indent   -> mini.indentscope
      --   picker   -> telescope.nvim           lazygit  -> lazygit in tmux
      --   terminal -> tmux                     notifier -> off (see theme.lua)
      opts = {
         -- Disable heavy features (LSP, Treesitter, etc.) for files over 1.5 MB
         -- and notify when it happens (both snacks defaults).
         bigfile = {},

         -- Speed up initial file rendering when you run `nvim <file>` from
         -- the command line. Provides faster time-to-first-render.
         quickfile = {},

         -- Enhanced sign column (gutter) rendering with better visual styling.
         -- The sign column shows line numbers, git changes, diagnostics, etc.
         statuscolumn = {},
      },
   },
}
