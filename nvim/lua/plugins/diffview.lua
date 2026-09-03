-- Diffview complements lazygit (`<leader>gg`) rather than duplicating it:
-- lazygit writes history (stage, commit, rebase), diffview reads it in real
-- Neovim buffers so LSP, jumps, and search work inside a review.
--
-- User plugins are eager by default here (see `lua/config/lazy.lua`), so this
-- spec opts out explicitly — `cmd`/`keys` load it on first use.
return {
  "sindrets/diffview.nvim",
  lazy = true,
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewFileHistory" },
  keys = {
    {
      "<leader>gd",
      function()
        -- Toggle: a second press closes the tab instead of stacking another.
        if require("diffview.lib").get_current_view() then
          vim.cmd("DiffviewClose")
        else
          vim.cmd("DiffviewOpen")
        end
      end,
      desc = "Diffview (working tree)",
    },
    { "<leader>gD", "<cmd>DiffviewOpen origin/HEAD...HEAD<cr>", desc = "Diffview (branch vs origin)" },
    { "<leader>gv", "<cmd>DiffviewFileHistory %<cr>", desc = "File history (current file)" },
    { "<leader>gV", "<cmd>DiffviewFileHistory<cr>", desc = "File history (repo)" },
    { "<leader>gv", "<cmd>'<,'>DiffviewFileHistory<cr>", desc = "File history (selection)", mode = "v" },
  },
  opts = {
    enhanced_diff_hl = true,
    view = {
      -- 3-way merge layout: OURS | TARGET | THEIRS, which is what makes
      -- conflict resolution here better than the default vimdiff.
      merge_tool = {
        layout = "diff3_mixed",
        disable_diagnostics = true,
      },
    },
    file_panel = {
      listing_style = "tree",
      win_config = { width = 30 },
    },
    keymaps = {
      view = {
        { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } },
        { "n", "<leader>e", "<cmd>DiffviewToggleFiles<cr>", { desc = "Toggle file panel" } },
      },
      file_panel = {
        { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } },
      },
      file_history_panel = {
        { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } },
      },
    },
  },
}
