-- =============================================================================
-- FILE: lua/config/plugins/theme.lua
-- Catppuccin colorscheme.
--
-- CATPPUCCIN FLAVOURS:
--   - latte     : Light theme (warm beige background)
--   - frappe    : Dark theme (grey-blue background)
--   - macchiato : Dark theme (deeper blue background)
--   - mocha     : Dark theme (darkest, brown-tinted)
--
-- HOW TO SWITCH THEMES:
--   :set background=light  -> Switches to latte (light mode)
--   :set background=dark   -> Switches to mocha (dark mode)
--
-- DOCUMENTATION:
--   > GitHub        : https://github.com/catppuccin/nvim
--   > Customization : https://github.com/catppuccin/nvim#customization
--   > Defaults      : catppuccin/lua/catppuccin/init.lua (default_options)
-- =============================================================================

local catppuccin_opts = {
   flavour = "auto", -- pick from `background` below based on 'background'
   background = {
      light = "latte",
      dark = "mocha",
   },

   -- Dim windows without focus to make the active window stand out
   dim_inactive = {
      enabled = true,
      shade = "dark",
      percentage = 0.25,
   },

   -- Default is { "italic" }; plain if/else/switch keywords instead
   styles = {
      conditionals = {},
   },

   -- Manually define integrations
   auto_integrations = false,
   integrations = {
      cmp = true, -- nvim-cmp completion menu
      gitsigns = true, -- Git change indicators
      mason = true, -- Mason package manager UI
      telescope = true, -- Telescope fuzzy finder
      -- HISTORY: was `whichkey`, which matches no integration module, so the
      -- which-key popup was not themed.
      which_key = true,
      mini = {
         enabled = true,
         indentscope_color = "", -- use catppuccin's default scope color
      },
      snacks = {
         enabled = true,
         indent_scope_color = "", -- use catppuccin's default scope color
      },
   },
}

return {
   {
      "catppuccin/nvim",
      -- Must override plugin name to use `require("catppuccin")`
      name = "catppuccin",
      -- Must load first to avoid plugins flashing with default theme
      priority = 1000,
      config = function()
         require("catppuccin").setup(catppuccin_opts)
         vim.cmd.colorscheme("catppuccin")
      end,
   },
}
