-- ============================================================================
-- FILE: lua/config/lazy.lua
-- Bootstraps the lazy.nvim plugin manager and imports plugin specs from
-- lua/config/plugins/. Nested dirs (notebook/, notes/, lsp/) are named
-- imports; custom/ is require-only and must not be imported.
--
-- COMMANDS:
--   > :Lazy : plugin UI (S=sync, U=update, X=clean)
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/folke/lazy.nvim
--
-- ============================================================================

-- Bootstrap: clone lazy.nvim if missing. Exits Neovim on failure, since no
-- plugin config can load without the manager.
-- DECISION: vim.uv with no vim.loop fallback; this config already requires
-- Neovim >= 0.12 (built-in treesitter, vim.lsp.config).
-- DECISION: vim.system():wait() returns the exit code and stderr together,
-- instead of reading the global vim.v.shell_error after vim.fn.system().
local lazy_path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazy_path) then
   local lazy_repo = "https://github.com/folke/lazy.nvim.git"
   local clone_cmd = {
      "git",
      "clone",
      "--filter=blob:none",
      "--branch=stable",
      lazy_repo,
      lazy_path,
   }
   local result = vim.system(clone_cmd, { text = true }):wait()
   if result.code ~= 0 then
      vim.api.nvim_echo({
         { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
         { result.stderr, "WarningMsg" },
         { "\nPress any key to exit..." },
      }, true, {})
      vim.fn.getchar()
      os.exit(1)
   end
end
vim.opt.runtimepath:prepend(lazy_path)

require("lazy").setup({
   spec = {
      { import = "config.plugins" }, -- lua/config/plugins/*.lua (not nested dirs)
      { import = "config.plugins.notebook" }, -- molten + quarto/otter
      { import = "config.plugins.notes" }, -- image, img-clip, obsidian, render-markdown
      { import = "config.plugins.lsp" }, -- lua/config/plugins/lsp/*.lua
   },
   checker = { enabled = true }, -- Check for plugin updates
   change_detection = { enabled = true, notify = false },
})
