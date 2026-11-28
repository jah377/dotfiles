-- ============================================================================
-- FILE: lua/config/plugins/tabout.lua
-- Use <TAB> to get out parentheses, quots, or similar contexts
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/abecodes/tabout.nvim
--
-- ============================================================================

return {
   {
      "abecodes/tabout.nvim",
      lazy = false,
      config = function()
         require("tabout").setup({
            -- Set to '' to disable
            tabkey = "<Tab>",
            backwards_tabkey = "<S-Tab>",
            -- Shift content if tab out is not possible
            act_as_tab = true,
            act_as_shift_tab = false,
            default_tab = "<C-t>",
            default_shift_tab = "<C-d>",
            enable_backwards = true,
            completion = false, -- <TAB> is not used by completion
            tabouts = {
               { open = "'", close = "'" },
               { open = '"', close = '"' },
               { open = "`", close = "`" },
               { open = "(", close = ")" },
               { open = "[", close = "]" },
               { open = "{", close = "}" },
            },
            -- Tab out if cursor at beginning of a filled element instead of
            -- shifting content
            ignore_beginning = true,
            exclude = {}, -- tabout will ignore these filetypes
         })
      end,
      dependencies = {
         "nvim-treesitter/nvim-treesitter",
         "L3MON4D3/LuaSnip",
         "hrsh7th/nvim-cmp",
      },
      opt = true, -- Set this to true if the plugin is optional
      event = "InsertCharPre", -- recommended by package author
      priority = 1000,
   },
   {
      "L3MON4D3/LuaSnip",
      keys = function() return {} end,
   },
}
