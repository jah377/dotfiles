-- =============================================================================
-- FILE: lua/config/plugins/custom/img_clip_helpers.lua
--
-- PURPOSE:
--   Shared helpers for note image paste. Used by notes/img-clip.lua
--   (paste/naming). image.nvim previews via standard note-relative links (no
--   custom resolve hook).
--
-- POLICY:
--   Images land in `<git-root>/assets/` for the current buffer
--   (`vim.fs.root(path, ".git")`). Links in notes are paths relative to the note
--   file that resolve to that asset. Naming: `{YYYYMMDD}-{lower_snake_case}`.
--
-- DECISION:
--   The module holds no state. The note directory for a paste is passed to
--   `markdown_image_template` by the caller (a per-paste `template` closure in
--   img-clip.lua). img-clip resets its per-call options on every entry point
--   (`paste_image`, `:PasteImage`, drag-and-drop), so the closure cannot leak
--   into a later paste. HISTORY: earlier revisions stored the directory in a
--   module field (`_paste_note_dir`) that the caller had to set and clear.
--
-- =============================================================================

-- Directory name under the git root for stored images.
local ASSETS_DIRNAME = "assets"

-- os.date format for the basename timestamp prefix (trailing "-" separates name).
local BASENAME_DATE_FORMAT = "%Y%m%d-"

local M = {}

---@param err "unsaved"|"no_git"|string|nil
---@return string
function M.destination_error_message(err)
   if err == "unsaved" then
      return "Save the file before pasting an image"
   elseif err == "no_git" then
      return "No git root found for this buffer"
   end
   return "Cannot determine image assets directory"
end

--- Absolute path to `<git-root>/<ASSETS_DIRNAME>` for the current buffer.
---@return string|nil assets, "unsaved"|"no_git"|nil err
function M.assets_dir()
   local path = vim.api.nvim_buf_get_name(0)
   if path == "" then return nil, "unsaved" end

   local root = vim.fs.root(path, ".git")
   if not root then return nil, "no_git" end
   return vim.fs.joinpath(root, ASSETS_DIRNAME), nil
end

--- Path of `target` relative to directory `start` (with `..` as needed).
--- Always joins with `/`: `\` is an escape character in Markdown.
---@param target string
---@param start string
---@return string
local function path_relative_to(target, start)
   local function split(path)
      local parts = {}
      for part in vim.fs.normalize(vim.fn.fnamemodify(path, ":p")):gmatch("[^/\\]+") do
         parts[#parts + 1] = part
      end
      return parts
   end

   local target_parts = split(target)
   local start_parts = split(start)

   local common = 0
   for i = 1, math.min(#target_parts, #start_parts) do
      if target_parts[i] ~= start_parts[i] then break end
      common = i
   end

   local result = {}
   for _ = common + 1, #start_parts do
      result[#result + 1] = ".."
   end
   for i = common + 1, #target_parts do
      result[#result + 1] = target_parts[i]
   end

   if #result == 0 then return "." end
   return table.concat(result, "/")
end

--- img-clip template: markdown image with a path relative to the note.
---@param context { file_path: string }|nil
---@param note_dir string|nil Directory of the note that started the paste; defaults to the current buffer's.
---@return string|nil
function M.markdown_image_template(context, note_dir)
   if type(context) ~= "table" or type(context.file_path) ~= "string" or context.file_path == "" then
      vim.notify("img-clip template missing file_path", vim.log.levels.ERROR)
      return nil
   end

   note_dir = note_dir or vim.fn.expand("%:p:h")
   local abs = context.file_path
   -- img-clip may hand back a path relative to the note; anchor it there, not at the CWD.
   if vim.fn.isabsolutepath(abs) == 0 then abs = vim.fs.joinpath(note_dir, abs) end
   return "![](" .. path_relative_to(abs, note_dir) .. ")"
end

--- Turn a human prompt into a filesystem-safe lower_snake_case slug.
---@param name string
---@return string
local function to_lower_snake_case(name)
   -- `[^%w]+` turns each run of separators into a single "_"; then trim the ends.
   local slug = name:lower():gsub("[^%w]+", "_"):gsub("^_", ""):gsub("_$", "")
   return slug
end

--- Prompt for a name, then return `{YYYYMMDD}-{snake}` (no extension).
--- Aborts with notify when destination is unavailable, input empty/invalid, or a
--- file with that basename already exists under the target assets directory.
---@return string|nil basename without extension
function M.prompt_asset_basename()
   local assets, err = M.assets_dir()
   if not assets then
      vim.notify(M.destination_error_message(err), vim.log.levels.ERROR)
      return nil
   end

   local input = vim.fn.input({ prompt = "Image name: " })
   if input == "" then return nil end

   local snake = to_lower_snake_case(input)
   if snake == "" then
      vim.notify("Image name is empty after normalizing to lower_snake_case", vim.log.levels.WARN)
      return nil
   end

   local basename = os.date(BASENAME_DATE_FORMAT) .. snake
   local existing = vim.fn.glob(vim.fs.joinpath(assets, basename) .. ".*", false, true)
   if #existing > 0 then
      vim.notify("Asset already exists: " .. existing[1], vim.log.levels.ERROR)
      return nil
   end

   return basename
end

return M
