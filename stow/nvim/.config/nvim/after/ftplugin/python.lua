local set = vim.opt_local

set.spell = true
set.shiftwidth = 4 -- spaces for auto-indent
set.tabstop = 4 -- display width of <tab> character
set.softtabstop = 4 -- spaces for <tab>
set.textwidth = 79 -- PEP 8 line length

-- Custom `formatexpr` (python_format.lua) uses `treesitter` to auto-wrap
-- comments and docstrings.  Must enable `t` to trigger auto-format;
-- `formatexpr` decides what to wrap.
set.formatoptions:append("t")
set.formatoptions:append("c")
vim.bo.formatexpr = "v:lua.require'config.filetype.python_format'.formatexpr()"

-- Auto-capitalize booleans (Python uses True/False, not true/false)
vim.cmd.inoreabbrev("<buffer> true True")
vim.cmd.inoreabbrev("<buffer> false False")
