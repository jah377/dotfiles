-- ============================================================================
-- FILE: lua/config/core/keymaps.lua
-- Plugin-independent keymaps. Plugin keymaps are in their config files.
-- Leader key is Space (set in globals.lua). Notation: <C-x>=Ctrl+x, n=normal
-- ============================================================================

--- Set a normal-mode keymap with a description.
-- @param lhs string: Key sequence to map (e.g. "<leader>bn").
-- @param rhs string|function: Command string or Lua function to run.
-- @param desc string: Description shown by which-key and `:map`.
local function nmap(lhs, rhs, desc)
   assert(type(lhs) == "string")
   assert(type(rhs) == "string" or type(rhs) == "function")
   assert(type(desc) == "string")
   vim.keymap.set("n", lhs, rhs, { desc = desc })
end

-- Editing --------------------------------------------------------------------

vim.keymap.set({ "i", "v", "c" }, "<C-g>", "<Esc>")

-- Use `M-del` to delete word (align with MacOS)
vim.keymap.set({ "i", "c" }, "<M-BS>", "<C-w>", { noremap = true })
vim.keymap.set("n", "<M-BS>", "db", { noremap = true })

-- Keep visual selection after indenting (default: deselect)
-- Useful for indenting same text multiple times
vim.keymap.set("v", "<", "<gv", { desc = "Indent left  and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Clipboard ------------------------------------------------------------------

nmap("<leader>ym", function()
   local messages = vim.fn.execute("messages")
   vim.fn.setreg("+", messages)
end, "[Y]ank [M]essages")

nmap("<leader>yf", function()
   local buf_name = vim.api.nvim_buf_get_name(0)
   vim.fn.setreg("+", vim.fn.fnamemodify(buf_name, ":t"))
end, "[Y]ank [F]ile")

nmap("<leader>yp", function()
   local buf_name = vim.api.nvim_buf_get_name(0)
   vim.fn.setreg("+", buf_name)
end, "[Y]ank [P]ath")

-- Navigation -----------------------------------------------------------------

-- Move cursor by visual/display lines instead of actual lines
-- Useful when text is softwrapped (eg. only visually wrapped)
nmap("j", "gj", "Move down (visual line)")
nmap("k", "gk", "Move up (visual line)")

nmap("<C-d>", "<C-d>zz", "Half page down (centered)")
nmap("<C-u>", "<C-u>zz", "Half page up (centered)")

-- Search ---------------------------------------------------------------------

-- Clear search highlighting on <esc>
nmap("<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight")

nmap("n", "nzzzv", "Next search result (centered)")
nmap("N", "Nzzzv", "Previous search result (centered)")

-- Buffers --------------------------------------------------------------------

nmap("<leader>bn", "<cmd>bnext<CR>", "[B]uffer [N]ext")
nmap("<leader>bp", "<cmd>bprevious<CR>", "[B]uffer [P]revious")
nmap("<leader>bd", "<cmd>bdelete<CR>", "[B]uffer [D]elete")
nmap("<leader>ba", "<cmd>wa | %bd<CR>", "[B]uffer [D]elete (save)")
nmap("<leader>bD", "<cmd>%bd<CR>", "[B]uffer [D]elete all")
nmap("<leader>bo", "<cmd>wa | %bd | e#<CR>", "[B]uffer [D]elete all others (save)")

-- Quickfix -------------------------------------------------------------------

-- Streamline working with quickfix list
-- Quickfix list built-in way to navigate through list of locations
nmap("<leader>qn", "<cmd>cnext<CR>", "[Q]uickfix [N]ext")
nmap("<leader>qp", "<cmd>cprev<CR>", "[Q]uickfix [P]revious")
nmap("<leader>qo", "<cmd>copen<CR>", "[Q]uickfix [O]pen")
nmap("<leader>qc", "<cmd>cclose<CR>", "[Q]uickfix [C]lose")

-- Spelling -------------------------------------------------------------------

-- Spelling commands
-- Toggle spell checking, navigate misspellings, and manage spell dictionary
nmap("<leader>ss", "<cmd>set spell!<CR>", "[S]pell toggle")
nmap("<leader>sn", "]s", "[S]pell [N]ext misspelling")
nmap("<leader>sp", "[s", "[S]pell [P]revious misspelling")
nmap("<leader>sa", "zg", "[S]pell [A]dd word to dictionary")
nmap("<leader>sA", "zug", "[S]pell undo [A]dd (remove from dictionary)")
nmap("<leader>sr", "zw", "[S]pell [R]emove word (mark wrong)")
nmap("<leader>sR", "zuw", "[S]pell undo [R]emove (unmark wrong)")
nmap("<leader>sf", "z=", "[S]pell [F]ix (suggest corrections)")
