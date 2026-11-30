--- Set a keymap with a description.
-- DECISION: every keymap goes through this helper so each one carries a
-- description (shown by which-key and `:map`). vim.keymap.set already
-- defaults to noremap, so no remap option is passed.
-- @param mode string|table: Mode short-name(s), e.g. "n" or { "i", "c" }.
-- @param lhs string: Key sequence to map (e.g. "<leader>bn").
-- @param rhs string|function: Command string or Lua function to run.
-- @param desc string: Description shown by which-key and `:map`.
-- @param opts table|nil: Extra vim.keymap.set options (e.g. { expr = true }).
local function map(mode, lhs, rhs, desc, opts)
   assert(type(mode) == "string" or type(mode) == "table")
   assert(type(lhs) == "string")
   assert(type(rhs) == "string" or type(rhs) == "function")
   assert(type(desc) == "string")
   assert(type(opts) == "table" or not opts)
   local keymap_opts = vim.tbl_extend("force", { desc = desc }, opts or {})
   vim.keymap.set(mode, lhs, rhs, keymap_opts)
end

--- Set a normal-mode keymap with a description. See `map`.
local function nmap(lhs, rhs, desc, opts) map("n", lhs, rhs, desc, opts) end

-- Editing --------------------------------------------------------------------

-- Use `M-del` to delete word (align with MacOS)
map({ "i", "c" }, "<M-BS>", "<C-w>", "Delete word before cursor")
nmap("<M-BS>", "db", "Delete word before cursor")

-- Enable multiple indentation calls of visual selection
map("x", "<", "<gv", "Indent left  and reselect")
map("x", ">", ">gv", "Indent right and reselect")

-- Clipboard ------------------------------------------------------------------

--- Copy the current buffer's file name to the system clipboard.
-- @param modifier string: fnamemodify() modifier, e.g. ":t" (tail) or ":p".
local function yank_file_name(modifier)
   local buf_name = vim.api.nvim_buf_get_name(0)
   if buf_name == "" then
      vim.notify("Buffer has no file name", vim.log.levels.WARN)
      return
   end
   vim.fn.setreg("+", vim.fn.fnamemodify(buf_name, modifier))
end

nmap("<leader>ym", function()
   local messages = vim.fn.execute("messages")
   vim.fn.setreg("+", messages)
end, "[Y]ank [M]essages")
nmap("<leader>yf", function() yank_file_name(":t") end, "[Y]ank [F]ile")
nmap("<leader>yp", function() yank_file_name(":p") end, "[Y]ank [P]ath")

-- Navigation -----------------------------------------------------------------

-- Move by visual lines when text is soft-wrapped (options.lua: wrap).
nmap("j", "v:count == 0 ? 'gj' : 'j'", "Move down (visual line)", { expr = true })
nmap("k", "v:count == 0 ? 'gk' : 'k'", "Move up (visual line)", { expr = true })

nmap("<C-d>", "<C-d>zz", "Half page down (centered)")
nmap("<C-u>", "<C-u>zz", "Half page up (centered)")

-- Search ---------------------------------------------------------------------

nmap("<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight")
nmap("n", "nzzzv", "Next search result (centered)")
nmap("N", "Nzzzv", "Previous search result (centered)")

-- Buffers --------------------------------------------------------------------

nmap("<leader>bn", "<cmd>bnext<CR>", "[B]uffer [N]ext")
nmap("<leader>bp", "<cmd>bprevious<CR>", "[B]uffer [P]revious")
nmap("<leader>bd", "<cmd>bdelete<CR>", "[B]uffer [D]elete")
nmap("<leader>ba", "<cmd>wa | %bd<CR>", "[B]uffer delete [A]ll (save)")
nmap("<leader>bD", "<cmd>%bd<CR>", "[B]uffer [D]elete all")
nmap("<leader>bo", "<cmd>wa | %bd | e#<CR>", "[B]uffer delete [O]thers (save)")

-- Quickfix -------------------------------------------------------------------

nmap("<leader>qn", "<cmd>cnext<CR>", "[Q]uickfix [N]ext")
nmap("<leader>qp", "<cmd>cprev<CR>", "[Q]uickfix [P]revious")
nmap("<leader>qo", "<cmd>copen<CR>", "[Q]uickfix [O]pen")
nmap("<leader>qc", "<cmd>cclose<CR>", "[Q]uickfix [C]lose")

-- Spelling -------------------------------------------------------------------

nmap("<leader>ss", "<cmd>set spell!<CR>", "[S]pell toggle")
nmap("<leader>sn", "]s", "[S]pell [N]ext misspelling")
nmap("<leader>sp", "[s", "[S]pell [P]revious misspelling")
nmap("<leader>sa", "zg", "[S]pell [A]dd word to dictionary")
nmap("<leader>sA", "zug", "[S]pell undo [A]dd (remove from dictionary)")
nmap("<leader>sr", "zw", "[S]pell [R]emove word (mark wrong)")
nmap("<leader>sR", "zuw", "[S]pell undo [R]emove (unmark wrong)")
nmap("<leader>sf", "z=", "[S]pell [F]ix (suggest corrections)")
