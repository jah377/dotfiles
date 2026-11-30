-- =============================================================================
-- FILE: lua/config/lsp/diagnostics.lua
-- Configures LSP diagnostic display (errors, warnings in sign column/virtual
-- text) and the position encoding shared by all LSP clients.
--
-- DOCUMENTATION:
--  > :help vim.diagnostic : Neovim diagnostic system
--  > :help vim.diagnostic.Opts : Configuration options
--  > :help vim.lsp.config : Configuration shared by all LSP clients ("*")
-- =============================================================================

-- Position encoding -----------------------------------------------------------

-- Advertise only UTF-16 so every server (pyright and ruff for Python) uses the
-- same encoding. Mixed encodings make Neovim warn "position_encoding param is
-- required" whenever a plugin requests positions without naming an encoding.
-- DECISION: pyright supports only UTF-16; ruff picks UTF-8 when offered it.
-- Offering only UTF-16 is the one choice both servers accept.
vim.lsp.config("*", {
   capabilities = {
      general = { positionEncodings = { "utf-16" } },
   },
})

-- Notifications ---------------------------------------------------------------

local POSITION_ENCODING_WARNING = "position_encoding param is required"

--- Wrap a notify function so it drops the position_encoding warning.
-- DECISION: with every client on UTF-16 (above), Neovim's fallback encoding
-- is always correct, so the warning carries no information. It comes from
-- plugins still calling vim.lsp.util.make_*_params without an encoding.
-- @param notify function: The vim.notify implementation to delegate to.
-- @return function: A vim.notify replacement.
local function filter_position_encoding_warning(notify)
   assert(type(notify) == "function")
   return function(msg, ...)
      -- `plain = true`: match literal text; "." in the message is not a wildcard.
      local is_string = type(msg) == "string"
      local is_encoding_warning = msg:find(POSITION_ENCODING_WARNING, 1, true)
      if is_string and is_encoding_warning then return end
      return notify(msg, ...)
   end
end

-- Wraps whichever vim.notify is installed when this file runs. init.lua loads
-- plugins first, so a notification plugin that replaces vim.notify during
-- setup is wrapped too.
vim.notify = filter_position_encoding_warning(vim.notify)

-- Diagnostic display ----------------------------------------------------------

local severity = vim.diagnostic.severity

vim.diagnostic.config({
   severity_sort = true,
   underline = { severity = severity.ERROR }, -- Only underline errors
   virtual_lines = { current_line = true }, -- Show diagnostic on cursor line (0.11+)
   -- Sign column icons (Nerd Font required - see globals.lua have_nerd_font)
   signs = {
      text = {
         [severity.ERROR] = "󰅚 ",
         [severity.WARN] = "󰀪 ",
         [severity.INFO] = "󰋽 ",
         [severity.HINT] = "󰌶 ",
      },
   },
})
