-- =============================================================================
-- FILE: lua/config/plugins/mason-tool-installer.lua
--
-- PURPOSE:
--   Configures mason-tool-installer, which automatically installs non-LSP
--   tools like formatters, linters, and debuggers via Mason. This ensures
--   your development tools are consistently available across machines.
--
-- WHAT'S THE DIFFERENCE FROM MASON-LSPCONFIG?
--   - mason-lspconfig.nvim : Installs LSP SERVERS (like pyright, lua_ls)
--     See: lua/config/plugins/lsp/mason.lua
--   - mason-tool-installer: Installs OTHER TOOLS (formatters, linters, DAP)
--     See: this file
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim
--   > Mason  : https://github.com/williamboman/mason.nvim
--
-- =============================================================================

return {
   {
      "WhoIsSethDaniel/mason-tool-installer.nvim",

      dependencies = {
         "williamboman/mason.nvim",
      },

      -- No event or keys - load eagerly to ensure tools install on startup.
      -- We want formatters available immediately when you open any file.

      -- lazy.nvim passes opts to require("mason-tool-installer").setup().
      -- Missing tools install on startup (run_on_start defaults to true).
      opts = {
         -- Tool names must match Mason's package names exactly.
         ensure_installed = {
            -- Lua formatter - enforces consistent code style
            "stylua",

            -- Python linter and formatter - extremely fast, replaces flake8/black
            "ruff",

            -- Python import sorter - organizes imports alphabetically
            "isort",

            -- Daemon version of Prettier (faster)
            -- Used for Markdown formatting
            "prettierd",

            -- Prettier itself - fallback if prettierd isn't available
            "prettier",

            -- YAML-specific linter and formatter
            "yamlfmt",
         },

         -- Automatically check for and install updates to these tools
         auto_update = true,
      },
   },
}
