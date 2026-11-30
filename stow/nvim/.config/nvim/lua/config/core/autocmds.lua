-- ============================================================================
-- FILE: lua/config/core/autocmds.lua
-- Autocommands: automatic actions triggered by events.
--
-- DOCUMENTATION:
--  > :help autocmd : https://neovim.io/doc/user/autocmd/
--  > :help autocmd-events : https://neovim.io/doc/user/autocmd/#_5.-events
--  > vim.api.nvim_create_autocmd : Neovim Lua API for auto-commands
-- ============================================================================

local autocmd = vim.api.nvim_create_autocmd

--- Create (or reset) an autocmd group and return its id.
-- DECISION: `clear = true` deletes the group's existing autocmds, so
-- re-sourcing this file replaces them instead of registering duplicates.
-- The returned id is passed to `group =` rather than the name string, so a
-- typo in a name fails here instead of silently creating an unrelated group.
-- @param name string: Group name, shown by `:autocmd <name>`.
-- @return number: Group id.
local function augroup(name)
   assert(type(name) == "string")
   return vim.api.nvim_create_augroup(name, { clear = true })
end

-- Appearance -----------------------------------------------------------------

-- Folded text renders like surrounding text (see options.lua: Folding).
-- DECISION: an autocmd is required because every colorscheme redefines the
-- Folded highlight when it loads, overwriting a one-time nvim_set_hl call.
autocmd("ColorScheme", {
   desc = "Link Folded highlight to Normal to suppress fold styling",
   group = augroup("FoldedHighlightGroup"),
   callback = function() vim.api.nvim_set_hl(0, "Folded", { link = "Normal" }) end,
})

-- See `:help vim.hl.on_yank`
autocmd("TextYankPost", {
   desc = "Highlight yanked text",
   group = augroup("HighlightYankGroup"),
   callback = function() vim.hl.on_yank() end,
})

-- Show cursorline only in the active window, and hide it in insert mode.
-- DECISION: the window variable `auto_cursorline` records that this autocmd
-- (not the user) turned cursorline off, so windows where the user disabled
-- cursorline manually are left alone.
local cursorline_group = augroup("ActiveCursorlineGroup")

autocmd({ "InsertLeave", "WinEnter" }, {
   desc = "Restore cursorline hidden by this autocmd",
   group = cursorline_group,
   callback = function()
      if vim.w.auto_cursorline then
         vim.wo.cursorline = true
         vim.w.auto_cursorline = false
      end
   end,
})

autocmd({ "InsertEnter", "WinLeave" }, {
   desc = "Hide cursorline in inactive window or insert mode",
   group = cursorline_group,
   callback = function()
      if vim.wo.cursorline then
         vim.w.auto_cursorline = true
         vim.wo.cursorline = false
      end
   end,
})

-- Buffers --------------------------------------------------------------------

autocmd("BufReadPost", {
   desc = "Restore last cursor position when reopening a file",
   group = augroup("LastCursorGroup"),
   callback = function(args)
      -- The `"` mark stores the cursor position from when the buffer was last
      -- exited (persisted in shada). Its line can exceed the buffer length if
      -- the file shrank since then, so it is range-checked before use.
      local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
      local line_count = vim.api.nvim_buf_line_count(args.buf)
      if mark[1] > 0 and mark[1] <= line_count then pcall(vim.api.nvim_win_set_cursor, 0, mark) end
   end,
})

-- Filetypes whose windows close with `q` or `<Esc>`.
-- HISTORY: Oil was listed as "Oil"; oil.nvim sets filetype "oil" (lowercase,
-- oil.nvim/lua/oil/init.lua), so the mapping never applied to Oil buffers.
local closeable_filetypes = {
   "help", -- Neovim help documentation (:help)
   "startuptime", -- :StartupTime profiling window
   "qf", -- Quickfix and location list windows
   "lspinfo", -- :LspInfo diagnostic window
   "man", -- man pages (:Man)
   "oil", -- Oil.nvim file explorer
   "checkhealth", -- :checkhealth diagnostic window
   "lazy", -- lazy.nvim plugin manager window
}

autocmd("FileType", {
   desc = "Close special buffers with q or <Esc>",
   group = augroup("CloseSpecialBufferGroup"),
   pattern = closeable_filetypes,
   callback = function(args)
      -- Unlisted buffers are hidden from :ls and skipped by :bnext/:bprevious.
      vim.bo[args.buf].buflisted = false
      local opts = { buffer = args.buf, silent = true, desc = "Close window" }
      vim.keymap.set("n", "q", "<cmd>close<CR>", opts)
      vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", opts)
   end,
})

-- Files ----------------------------------------------------------------------

autocmd("BufWritePre", {
   desc = "Create parent directories on save",
   group = augroup("CreateParentDirGroup"),
   callback = function(args)
      -- Skip remote paths such as scp://host/file or oil-ssh://host/file.
      if args.match:match("^%w%w+:[\\/][\\/]") then return end
      -- fs_realpath resolves symlinks but returns nil for a path that does not
      -- exist yet (the case this autocmd handles), hence the fallback.
      local file = vim.uv.fs_realpath(args.match) or args.match
      vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
   end,
})

-- Formatting -----------------------------------------------------------------

-- Disable auto-commenting when opening a new line from a comment.
-- DECISION: an autocmd is required because ftplugins reset formatoptions
-- after options.lua loads. See `:help fo-table` for the c, r, o flags.
autocmd("FileType", {
   desc = "Disable auto-commenting on new line",
   group = augroup("AutoCommentGroup"),
   callback = function() vim.opt_local.formatoptions:remove({ "c", "r", "o" }) end,
})
