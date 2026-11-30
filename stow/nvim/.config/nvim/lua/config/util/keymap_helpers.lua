-- =============================================================================
-- FILE: lua/config/util/keymap_helpers.lua
-- Shared helpers for defining keymaps with a required description.
--
-- DECISION: lives in its own module (not core/keymaps.lua) so files such as
-- lsp/keymaps.lua can reuse the helpers. core/keymaps.lua is a script with
-- side effects (it sets keymaps when required), so requiring it from another
-- file to reach a helper would re-run those side effects.
--
-- DOCUMENTATION:
--  > :help vim.keymap.set
-- =============================================================================

local keymap_helpers = {}

--- Set a keymap with a description.
-- DECISION: every keymap goes through this helper so each one carries a
-- description (shown by which-key and `:map`). vim.keymap.set already
-- defaults to noremap, so no remap option is passed.
-- @param mode string|table: Mode short-name(s), e.g. "n" or { "i", "c" }.
-- @param lhs string: Key sequence to map (e.g. "<leader>bn").
-- @param rhs string|function: Command string or Lua function to run.
-- @param desc string: Description shown by which-key and `:map`.
-- @param opts table|nil: Extra vim.keymap.set options (e.g. { expr = true }).
function keymap_helpers.map(mode, lhs, rhs, desc, opts)
   assert(type(mode) == "string" or type(mode) == "table")
   assert(type(lhs) == "string")
   assert(type(rhs) == "string" or type(rhs) == "function")
   assert(type(desc) == "string")
   assert(type(opts) == "table" or not opts)
   local keymap_opts = vim.tbl_extend("force", { desc = desc }, opts or {})
   vim.keymap.set(mode, lhs, rhs, keymap_opts)
end

--- Set a normal-mode keymap with a description. See `keymap_helpers.map`.
function keymap_helpers.nmap(lhs, rhs, desc, opts)
   local normal_mode = "n"
   keymap_helpers.map(normal_mode, lhs, rhs, desc, opts)
end

return keymap_helpers
