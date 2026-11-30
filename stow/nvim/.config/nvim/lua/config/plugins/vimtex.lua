-- =============================================================================
-- FILE: lua/config/plugins/vimtex.lua
-- LaTeX support: compilation, PDF viewing, and syntax highlighting.
--
-- PREREQUISITES:
--   - MacTeX: brew install --cask mactex (includes latexmk)
--   - Skim PDF viewer: brew install --cask skim
--
-- DOCUMENTATION:
--   > GitHub : https://github.com/lervag/vimtex
--   > :help vimtex
-- =============================================================================

return {
   "lervag/vimtex",
   -- Must not lazy-load (see VimTeX's README)
   lazy = false,
   -- Must configure settings before plugin loads
   init = function()
      -- PDF viewer. Skim supports SyncTeX, which links source lines and PDF
      -- positions in both directions (forward search: source -> PDF; inverse
      -- search: Cmd-click in PDF -> source). DECISION: Preview.app has no
      -- SyncTeX support, and Zathura is not available via Homebrew on macOS.
      vim.g.vimtex_view_method = "skim"

      -- latexmk reruns pdflatex, bibtex, etc. as many times as needed to
      -- resolve references and citations.
      vim.g.vimtex_compiler_method = "latexmk"
   end,
}
