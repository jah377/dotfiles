-- =============================================================================
-- FILE: lua/config/plugins/custom/quarto_extras.lua
--
-- PURPOSE:
--   Utility functions for navigating and manipulating code cells in .qmd
--   (Quarto markdown) files. Used by notebook/molten.lua for buffer-local keymaps.
--
-- DECISION:
--   Fence searching and cell insertion live in private helpers
--   (`find_next_fence`, `insert_cell`) so the public keymap functions share one
--   implementation. HISTORY: earlier revisions copied the next-fence loop into
--   `run_cell_and_advance` and the template insert into three functions.
--
-- =============================================================================

local M = {}

local FENCE_OPEN = "^```{"
local FENCE_CLOSE = "^```%s*$"
local CELL_TEMPLATE = { "", "```{python}", "", "```" }

-- Returns (cell_start, cell_end) as 1-based line numbers, or (nil, nil).
-- Warns unless opts.silent is set. Validates cursor is inside the found range.
local function find_cell_boundaries(row, opts)
   opts = opts or {}
   local function fail(msg)
      if not opts.silent then vim.notify(msg, vim.log.levels.WARN) end
      return nil, nil
   end

   local lines_above = vim.api.nvim_buf_get_lines(0, 0, row, false)
   local cell_start
   for i = #lines_above, 1, -1 do
      if lines_above[i]:match(FENCE_OPEN) then
         cell_start = i
         break
      end
   end
   if not cell_start then return fail("Not inside a code cell") end

   local lines_below = vim.api.nvim_buf_get_lines(0, cell_start, -1, false)
   local cell_end
   for i, line in ipairs(lines_below) do
      if line:match(FENCE_CLOSE) then
         cell_end = cell_start + i
         break
      end
   end
   if not cell_end then return fail("Could not find end of code cell") end

   -- The nearest opening fence above can belong to an earlier, already-closed cell
   if cell_end < row then return fail("Not inside a code cell") end

   return cell_start, cell_end
end

-- Returns the 1-based line of the next opening fence below `row`, or nil.
-- Starts after `row` so the current cell's fence is never re-matched.
local function find_next_fence(row)
   local lines = vim.api.nvim_buf_get_lines(0, row, -1, false)
   for i, line in ipairs(lines) do
      if line:match(FENCE_OPEN) then return row + i end
   end
   return nil
end

-- Inserts CELL_TEMPLATE after 0-based line `at` and puts the cursor on its
-- empty content line (template line 3).
local function insert_cell(at)
   vim.api.nvim_buf_set_lines(0, at, at, false, CELL_TEMPLATE)
   vim.api.nvim_win_set_cursor(0, { at + 3, 0 })
end

-- Lands on the first content line inside the next cell.
function M.goto_next_cell()
   local fence = find_next_fence(vim.api.nvim_win_get_cursor(0)[1])
   if not fence then
      vim.notify("No next cell", vim.log.levels.WARN)
      return
   end
   vim.api.nvim_win_set_cursor(0, { math.min(fence + 1, vim.api.nvim_buf_line_count(0)), 0 })
end

-- Two-pass: pass 1 skips the current cell's opening fence, pass 2 finds the one before it.
function M.goto_prev_cell()
   local row = vim.api.nvim_win_get_cursor(0)[1]
   local lines = vim.api.nvim_buf_get_lines(0, 0, row - 1, false)

   local search_end = #lines
   for i = #lines, 1, -1 do
      if lines[i]:match(FENCE_OPEN) then
         search_end = i - 1
         break
      end
   end

   for i = search_end, 1, -1 do
      if lines[i]:match(FENCE_OPEN) then
         vim.api.nvim_win_set_cursor(0, { i + 1, 0 })
         return
      end
   end
   vim.notify("No previous cell", vim.log.levels.WARN)
end

function M.select_cell_contents()
   local cell_start, cell_end = find_cell_boundaries(vim.api.nvim_win_get_cursor(0)[1])
   if not cell_start then return end

   local content_start = cell_start + 1
   local content_end = cell_end - 1
   if content_start > content_end then
      vim.notify("Code cell is empty", vim.log.levels.WARN)
      return
   end

   vim.api.nvim_win_set_cursor(0, { content_start, 0 })
   vim.cmd("normal! V")
   vim.api.nvim_win_set_cursor(0, { content_end, 0 })
end

function M.delete_current_cell_contents()
   local cell_start, cell_end = find_cell_boundaries(vim.api.nvim_win_get_cursor(0)[1])
   if not cell_start then return end

   vim.api.nvim_buf_set_lines(0, cell_start, cell_end - 1, false, { "" })
   vim.api.nvim_win_set_cursor(0, { cell_start + 1, 0 })
end

function M.delete_current_cell()
   local cell_start, cell_end = find_cell_boundaries(vim.api.nvim_win_get_cursor(0)[1])
   if not cell_start then return end

   vim.api.nvim_buf_set_lines(0, cell_start - 1, cell_end, false, {})
   vim.api.nvim_win_set_cursor(0, { math.min(cell_start, vim.api.nvim_buf_line_count(0)), 0 })
end

-- Inside a cell: insert after its closing fence. Outside: insert below the cursor.
function M.insert_cell_below()
   local row = vim.api.nvim_win_get_cursor(0)[1]
   local _, cell_end = find_cell_boundaries(row, { silent = true })
   insert_cell(cell_end or row)
   vim.cmd("startinsert")
end

-- Inside a cell: insert before its opening fence. Outside: insert above the cursor.
function M.insert_cell_above()
   local row = vim.api.nvim_win_get_cursor(0)[1]
   local cell_start = find_cell_boundaries(row, { silent = true })
   insert_cell((cell_start or row) - 1)
   vim.cmd("startinsert")
end

-- Runs the current cell, then moves to the next one, creating it if none exists.
function M.run_cell_and_advance()
   local ok, runner = pcall(require, "quarto.runner")
   if not ok then
      vim.notify("quarto.runner is not available", vim.log.levels.ERROR)
      return
   end
   runner.run_cell()

   local row = vim.api.nvim_win_get_cursor(0)[1]
   local fence = find_next_fence(row)
   if fence then
      vim.api.nvim_win_set_cursor(0, { math.min(fence + 1, vim.api.nvim_buf_line_count(0)), 0 })
      return
   end

   local _, cell_end = find_cell_boundaries(row)
   if not cell_end then
      vim.notify("Could not determine cell boundaries to insert next cell", vim.log.levels.WARN)
      return
   end
   insert_cell(cell_end)
end

-- Restarts the first active Molten kernel (bang clears all outputs).
function M.restart_kernel()
   local ok, kernels = pcall(vim.fn.MoltenRunningKernels, true)
   if not ok then
      vim.notify("Molten is not loaded — run :UpdateRemotePlugins and restart Neovim", vim.log.levels.ERROR)
      return
   end
   if #kernels == 0 then
      vim.notify("No active kernel", vim.log.levels.WARN)
      return
   end
   vim.cmd({ cmd = "MoltenRestart", args = { kernels[1] }, bang = true })
end

function M.replace_block_lang()
   local cell_start = find_cell_boundaries(vim.api.nvim_win_get_cursor(0)[1])
   if not cell_start then return end

   vim.api.nvim_win_set_cursor(0, { cell_start, 0 })
   vim.cmd("normal! 0f{di{")
   vim.cmd("startinsert")
end

return M
