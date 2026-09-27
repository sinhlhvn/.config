-- The navigation bar an IDE puts above the editor: the path to the symbol the
-- cursor is in, drawn from LSP document symbols and falling back to treesitter.
--
-- It is interactive, not decoration: `<leader>;` labels every component so a
-- keystroke jumps to that symbol or opens a menu of its siblings.
return {
  "Bekaboo/dropbar.nvim",
  event = "LazyFile",
  keys = {
    {
      "<leader>;",
      function()
        require("dropbar.api").pick()
      end,
      desc = "Breadcrumbs (pick)",
    },
  },
  opts = {
    bar = {
      -- Stock dropbar also opens on cursor hold. Keep the bar static and let
      -- the picker be the only thing that pops a menu.
      hover = false,
    },
    menu = {
      -- The menu is a float; give it the same rounded border as the rest.
      win_configs = { border = "rounded" },
    },
  },
}
