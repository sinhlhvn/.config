-- Git state as colour in the gutter and on the line, the way JetBrains and
-- GitLens show it. LazyVim already configures the signs and the `]h`/`[h`
-- navigation; this only adds the two things it leaves off.
return {
  "lewis6991/gitsigns.nvim",
  opts = {
    -- Tint the line *number* by hunk status as well as the sign column, so the
    -- change is visible even where a sign is covered by a diagnostic.
    numhl = true,

    -- Blame for the current line, as dimmed virtual text at end of line.
    current_line_blame = true,
    current_line_blame_opts = {
      virt_text_pos = "eol",
      delay = 300,
      ignore_whitespace = true,
    },
    current_line_blame_formatter = "  <author>, <author_time:%R> · <summary>",
  },
}
