-- =============================================================================
-- FILE: lua/config/lsp/keymaps.lua
-- LSP keymaps, active only in buffers where a language server attaches.
-- Built-in (Neovim 0.10+): K=hover, C-S=signature, C-]=definition, C-O=back
--
-- DOCUMENTATION:
--  > :help LspAttach : Event fired when a client attaches to a buffer
--  > :help lsp-defaults : Keymaps Neovim already provides
-- =============================================================================

local keymap_helpers = require("config.util.keymap_helpers")

local DESC_PREFIX = "LSP: "

--- Set the LSP keymaps for one buffer.
-- DECISION: `goto-preview` and `telescope` are required here, not at the top
-- of the file. goto-preview is lazy-loaded on LspAttach
-- (plugins/lsp/goto-preview.lua), and a top-level require would force both
-- plugins to load at startup instead.
-- @param bufnr number: Buffer the language server attached to.
local function set_lsp_keymaps(bufnr)
   assert(type(bufnr) == "number")

   --- Buffer-local keymap whose description is prefixed with "LSP: ".
   local function lsp_map(mode, lhs, rhs, desc)
      local opts = { buffer = bufnr, silent = true }
      keymap_helpers.map(mode, lhs, rhs, DESC_PREFIX .. desc, opts)
   end

   local goto_preview = require("goto-preview")
   local builtin = require("telescope.builtin")

   -- Server ------------------------------------------------------------------

   lsp_map("n", "<leader>lx", "<cmd>LspRestart<CR>", "Restart")

   -- Preview (floating window) -----------------------------------------------
   --  > definition : where variable was created
   --  > declaration : unless in C/C++, same as definition
   --  > references : Telescope-backend to see where used
   --  > implementation : where abstract classes defined
   --  > type-definition : where type/class/interface defined

   lsp_map("n", "<leader>ld", goto_preview.goto_preview_definition, "Preview Definition")
   lsp_map("n", "<leader>lD", goto_preview.goto_preview_declaration, "Preview Declaration")
   lsp_map("n", "<leader>lr", goto_preview.goto_preview_references, "Preview References")
   lsp_map("n", "<leader>li", goto_preview.goto_preview_implementation, "Preview Implementation")
   lsp_map("n", "<leader>lt", goto_preview.goto_preview_type_definition, "Preview Type Definition")

   -- Symbols (Telescope) -----------------------------------------------------

   -- Symbols across the entire workspace (other files included)
   lsp_map("n", "<leader>lsw", builtin.lsp_workspace_symbols, "Workspace Symbols")

   -- Symbols in the current file, in order of appearance.
   -- The substring sorter keeps file order instead of ranking by fuzzy score.
   lsp_map("n", "<leader>lss", function()
      builtin.lsp_document_symbols({
         sorting_strategy = "ascending",
         sorter = require("telescope.sorters").get_substr_matcher(),
      })
   end, "Document Symbols")

   lsp_map("n", "<leader>lsc", function()
      local symbols = { "Class" }
      builtin.lsp_document_symbols({ symbols = symbols })
   end, "Document Classes")

   lsp_map("n", "<leader>lsf", function()
      local symbols = { "Function", "Method" }
      builtin.lsp_document_symbols({ symbols = symbols })
   end, "Document Functions")

   -- Editing -----------------------------------------------------------------

   -- Automated fixes/refactorings offered by the server
   lsp_map("n", "<leader>la", vim.lsp.buf.code_action, "Code Action")

   -- Rename symbol under cursor throughout entire project
   lsp_map("n", "<leader>ln", vim.lsp.buf.rename, "Rename")

   -- Format the visual selection via the server.
   -- Whole-file formatting is handled by `conform.nvim` (plugins/conform.lua).
   lsp_map("v", "<leader>lf", vim.lsp.buf.format, "Format Range")

   -- Diagnostics -------------------------------------------------------------

   -- Quickfix navigation keymaps are defined in core/keymaps.lua
   lsp_map("n", "<leader>lq", vim.diagnostic.setqflist, "Quickfix List")
   lsp_map("n", "<leader>lT", function()
      local is_enabled = vim.diagnostic.isn_enabled()
      vim.diagnostic.enable(not is_enabled)
   end, "Toggle Diagnostics")
   lsp_map("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, "Previous Diagnostic")
   lsp_map("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, "Next Diagnostic")

   -- Call hierarchy and signature --------------------------------------------

   -- Parameter names and types (`CTRL-S` does the same in insert mode)
   lsp_map("n", "<leader>lk", vim.lsp.buf.signature_help, "Signature Help")
   lsp_map("n", "<leader>lc", vim.lsp.buf.incoming_calls, "Incoming Calls")
   lsp_map("n", "<leader>lC", vim.lsp.buf.outgoing_calls, "Outgoing Calls")
end

-- DECISION: `clear = true` deletes the group's existing autocmds, so
-- re-sourcing this file replaces them instead of registering duplicates
-- (same pattern as core/autocmds.lua).
vim.api.nvim_create_autocmd("LspAttach", {
   desc = "Set buffer-local LSP keymaps",
   group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
   callback = function(event) set_lsp_keymaps(event.buf) end,
})
