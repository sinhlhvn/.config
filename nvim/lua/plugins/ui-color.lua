-- Colour that carries information, the way an IDE does: bracket depth, indent
-- depth, and the literal colour behind a hex/rgb/hsl value.
--
-- Everything here shares one palette, the seven `RainbowDelimiter*` groups.
-- Dracula defines them in `lua/plugins/colorscheme.lua` (its `overrides`);
-- Catppuccin's own `rainbow_delimiters` integration defines them for Latte.
-- rainbow-delimiters.nvim registers its stock values with `default = true`, so
-- both themes' definitions win over them.

-- Rainbow order, shared by the delimiters and the indent guides so a bracket
-- and the indent column it opens carry the same colour. `Cyan` is left out:
-- Dracula's cyan is its `Blue` here, and a seven-step rotation reads better
-- when no two steps are neighbours. `Pink` is ours, not a stock group.
local rainbow = {
  "RainbowDelimiterRed",
  "RainbowDelimiterOrange",
  "RainbowDelimiterYellow",
  "RainbowDelimiterGreen",
  "RainbowDelimiterBlue",
  "RainbowDelimiterViolet",
  "RainbowDelimiterPink",
}

return {
  -- Bracket pairs coloured by nesting depth.
  --
  -- Eager, like the rest of `lua/plugins/` here: the plugin attaches from a
  -- `FileType` autocmd, so loading it on `LazyFile` is too late for the buffer
  -- that triggered the event and the first file opened stays uncoloured.
  {
    "HiPhish/rainbow-delimiters.nvim",
    config = function()
      -- `setup` only assigns `vim.g.rainbow_delimiters`; nothing else to do.
      require("rainbow-delimiters.setup").setup({
        highlight = rainbow,
        -- Brackets in a comment are prose, not structure. `blacklist` takes
        -- language names, and `comment` is the injected parser LazyVim's
        -- treesitter setup runs inside comment bodies.
        blacklist = { "comment" },
      })
    end,
  },

  -- Swatch next to every colour literal, like VS Code's colour decorators.
  {
    "brenoprata10/nvim-highlight-colors",
    event = "LazyFile",
    opts = {
      -- A virtual swatch rather than repainting the text's own background:
      -- recolouring the literal destroys the syntax highlighting around it and
      -- fights the transparent background the dark theme relies on.
      render = "virtual",
      virtual_symbol = "󰝤",
      virtual_symbol_position = "inline",
      virtual_symbol_suffix = " ",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_var_usage = true,
      enable_named_colors = false, -- "red"/"blue" in prose is a false positive
      enable_tailwind = true,
    },
  },

  -- Indent guides in the same depth colours, with the active scope drawn as a
  -- bracket around the block instead of a bare vertical line.
  {
    "folke/snacks.nvim",
    opts = {
      indent = {
        indent = { hl = rainbow },
        scope = { hl = rainbow },
        chunk = { enabled = true, hl = rainbow },
      },
    },
  },
}
