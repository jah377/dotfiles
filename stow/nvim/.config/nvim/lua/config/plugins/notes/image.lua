-- =============================================================================
-- FILE: lua/config/plugins/notes/image.lua
--
-- PURPOSE:
--   Kitty Graphics Protocol image rendering for Markdown/Quarto notes and for
--   Molten plots. molten-nvim is ft=quarto and lists image.nvim as a
--   dependency, so this spec is not force-loaded at startup.
--
-- NOTES:
--   - WezTerm + tmux: TERM must be xterm-kitty (tmux default-terminal), Kitty
--     terminfo installed (scripts/wezterm.sh), allow-passthrough on
--   - Needs ImageMagick CLI (`brew install imagemagick`) for magick_cli
--   - Image links are note-relative (from img-clip paste); no custom
--     resolve_image_path hook
--   - Remote images disabled: badge SVGs break ImageMagick identify
--   - Run :ImageReport to verify image setup
--
-- KEYMAPS (markdown / quarto):
--   <leader>it  : Toggle cursor-only vs all-in-view image preview
--
-- DOCUMENTATION:
--   > image.nvim   : https://github.com/3rd/image.nvim
--
-- =============================================================================

local doc_filetypes = { "markdown", "quarto" }

return {
   "3rd/image.nvim",

   -- build=false skips luarocks/magick rock; magick_cli uses system
   -- ImageMagick.
   build = false,

   ft = doc_filetypes,

   opts = {
      backend = "kitty",
      max_height_window_percentage = 50,
      max_width_window_percentage = 50,
      -- Prevent image + telescope/oil overlap
      window_overlap_clear_enabled = true,
      tmux_show_only_in_active_window = true,
      -- Clear on FocusLost, restore on FocusGained; stops stale overlays on
      -- pane switch. Needs tmux focus-events on.
      editor_only_render_when_focused = true,

      integrations = {
         markdown = {
            enabled = true,
            filetypes = doc_filetypes,
            -- Want to see image while taking notes
            floating_windows = false, -- show in document
            only_render_image_at_cursor = false, -- always display image
            clear_in_insert_mode = false, -- always display image
            -- Remote images are mostly SVG badges (shields.io) that image.nvim
            -- saves as .png, so ImageMagick fails on them. resolve_image_path
            -- never sees remote URLs, so there is no per-URL filter.
            download_remote_images = false,
         },
         -- Disable unused document integrations so toggle re-setup stays cheap
         neorg = { enabled = false },
         typst = { enabled = false },
         asciidoc = { enabled = false },
         html = { enabled = false },
         css = { enabled = false },
         org = { enabled = false },
         syslang = { enabled = false },
      },
   },

   config = function(_, opts)
      local image = require("image")
      image.setup(opts)

      local function toggle_cursor_only()
         local md = opts.integrations.markdown
         md.only_render_image_at_cursor = not md.only_render_image_at_cursor
         -- Re-setup required: setup deep-copies integration options into an
         -- internal ctx.
         image.clear()
         image.setup(opts)
         local msg = "Images: all in view"
         if md.only_render_image_at_cursor then msg = "Images: cursor only" end
         vim.notify(msg, vim.log.levels.INFO)
      end

      local lazy_ft = require("config.plugins.custom.lazy_ft")
      lazy_ft.on_filetypes("image-toggle-keymap", doc_filetypes, function(bufnr)
         vim.keymap.set("n", "<leader>it", toggle_cursor_only, {
            buffer = bufnr,
            desc = "[I]mage preview [T]oggle",
         })
      end)
   end,
}
