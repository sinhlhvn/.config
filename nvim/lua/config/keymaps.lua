-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("i", "jk", "<Esc>", { noremap = true, silent = true })

-- Copy the current location as a `file:line` reference, e.g.
-- `lua/config/keymaps.lua:12`. A visual selection yields a range
-- (`...:12-18`). Paths are relative to the cwd so the result pastes straight
-- into a review comment, an issue, or an agent prompt.
local function copy_location(absolute)
  return function()
    local path = vim.fn.expand(absolute and "%:p" or "%:~:.")
    if path == "" then
      vim.notify("Buffer has no file name", vim.log.levels.WARN)
      return
    end

    -- `line("v")` is the anchor of the *live* selection, so this works without
    -- leaving visual mode first; `'<`/`'>` would still hold the previous one.
    local mode = vim.fn.mode()
    local visual = mode == "v" or mode == "V" or mode == "\22"
    local first, last = vim.fn.line("."), vim.fn.line(".")
    if visual then
      first, last = vim.fn.line("v"), vim.fn.line(".")
      if first > last then
        first, last = last, first
      end
    end

    local ref = path .. ":" .. first
    if last > first then
      ref = ref .. "-" .. last
    end

    if visual then
      -- match `y`: drop back to normal mode once the location is captured
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
    end

    vim.fn.setreg("+", ref)
    vim.notify(ref, vim.log.levels.INFO, { title = "Copied location" })
  end
end

vim.keymap.set({ "n", "x" }, "<leader>yl", copy_location(false), { desc = "Copy location (file:line)" })
vim.keymap.set({ "n", "x" }, "<leader>yL", copy_location(true), { desc = "Copy location (absolute)" })

-- Reveal the current file in Finder (`open -R` selects it inside its folder).
vim.keymap.set("n", "<leader>fo", function()
  local path = vim.fn.expand("%:p")
  if path == "" or vim.fn.filereadable(path) == 0 then
    -- unsaved/scratch buffer: fall back to the cwd
    path = vim.fn.getcwd()
    vim.system({ "open", path })
  else
    vim.system({ "open", "-R", path })
  end
  vim.notify(path, vim.log.levels.INFO, { title = "Revealed in Finder" })
end, { desc = "Reveal in Finder" })
