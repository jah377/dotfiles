-- =============================================================================
-- FILE: lua/config/plugins/vim-tmux-navigator.lua
-- Move between Neovim splits and tmux panes with the same keys:
-- <C-h>/<C-j>/<C-k>/<C-l> (left/down/up/right), <C-\> (previous pane).
--
-- PREREQUISITE:
--   tmux must forward these keys to Neovim; see
--   stow/tmux/.config/tmux/conf.d/bindings.conf ("vim-tmux-navigator").
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/christoomey/vim-tmux-navigator
--   > :help tmux-navigator
-- =============================================================================

return {
   "christoomey/vim-tmux-navigator",
   -- must load at startup to always define plugin mappings
   lazy = false,
   init = function()
      -- Keep a zoomed tmux pane zoomed when navigating out of Neovim. Must be
      -- set before the plugin loads, or the plugin defaults it to 0.
      vim.g.tmux_navigator_preserve_zoom = 1
   end,
}
