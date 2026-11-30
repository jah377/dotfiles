-- Leader key = Space. <leader>ff means "Space, then f, then f"
-- MUST be set before plugins load or they'll use default backslash
vim.g.mapleader = " "

-- Local leader for filetype-specific keymaps (also Space for consistency)
vim.g.maplocalleader = " "

-- Enables Nerd Font icons in plugins. Requires Nerd Font in terminal.
-- Download: https://www.nerdfonts.com/
vim.g.have_nerd_font = true

-- Python provider for molten-nvim remote plugin. Points to dedicated venv
-- with pynvim installed (required for :UpdateRemotePlugins and Jupyter kernel execution).
vim.g.python3_host_prog = vim.fn.expand("~/.venvs/nvim-python/bin/python")
