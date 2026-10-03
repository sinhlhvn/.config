-- Dark and light are two different colorschemes, not one scheme with a flipped
-- `background`: Dracula ships no light variant. The pairing (Dracula / Catppuccin
-- Latte) is the same one `~/.config/wezterm/wezterm.lua` and the Herdr config use,
-- so a mode switch moves the terminal, the multiplexer chrome and the editor to
-- the same palette.
--
-- Latte earns the light slot on contrast: its body text is 7.06:1 on its own
-- background, against 4.52:1 for Tokyo Night Day and 6.66:1 for Rose Pine Dawn.
local schemes = { dark = "dracula", light = "catppuccin-latte" }

--- Which scheme the current `background` calls for.
local function scheme_for_background()
  return schemes[vim.o.background] or schemes.dark
end

-- Latte roles used by the overrides below, spelled out so the intent of each
-- choice is visible at the point of use.
--
-- `text`, `subtext0` and `accent` deliberately depart from stock Latte, and match
-- the values `~/.config/herdr/config.toml` uses for the same three roles so the
-- editor and the multiplexer chrome agree:
--
--   text     #2e3145  11.31:1 on base, against Latte's own 7.06:1
--   subtext0 #494c66   7.40:1, up from 4.37:1 — stock Latte missed AA here
--   accent   #c2410c   4.58:1; Latte's peach (#fe640b) is 2.64:1 and fails 3:1
-- Latte's syntax palette, darkened to clear 4.5:1 on `base`.
--
-- Stock Latte tunes its accent hues for a *light-grey* UI, not for 10pt code on
-- it: `peach` lands at 2.64:1, `yellow` at 2.31:1, `pink` at 2.34:1. That is the
-- same failure already called out for `accent` above, just spread across the
-- roles that cover most of a source file. Each value below keeps catppuccin's
-- hue and saturation and only drops lightness until it reaches 4.5:1, so the
-- theme still reads as Latte.
--
-- `mauve` (4.79:1) and `red` (4.80:1) already passed and are left alone.
--
-- These feed `color_overrides`, so every group catppuccin derives from them
-- moves too — including the six `RainbowDelimiter*` groups its integration
-- builds, which were the worst offenders on this side.
local latte_syntax = {
  peach = "#be4601", -- 4.57:1, was 2.64 — constants, numbers, builtins
  yellow = "#996114", -- 4.56:1, was 2.31 — types, constructors
  green = "#327c21", -- 4.60:1, was 2.96 — strings
  lavender = "#3d5afc", -- 4.57:1, was 2.81 — properties, struct fields
  blue = "#1761f5", -- 4.57:1, was 4.34 — functions
  sky = "#0374a1", -- 4.62:1, was 2.47 — operators
  maroon = "#d61d2d", -- 4.56:1, was 3.48 — parameters
  teal = "#13797e", -- 4.57:1, was 3.31 — docstrings
  pink = "#c71f9a", -- 4.54:1, was 2.34 — string escapes, rainbow step 7
}

local latte = {
  base = "#eff1f5",
  mantle = "#e6e9ef",
  surface0 = "#ccd0da",
  surface1 = "#bcc0cc",
  overlay0 = "#9ca0b0",
  overlay1 = "#8c8fa1",
  subtext0 = "#494c66",
  text = "#2e3145",
  accent = "#c2410c",
  pink = latte_syntax.pink,
}

return {
  {
    "Mofiqul/dracula.nvim",
    priority = 1000,
    opts = {
      -- Let WezTerm control the actual opacity for the editor and Snacks.
      transparent_bg = true,
      show_end_of_buffer = false,
      italic_comment = true,
      lualine_bg_color = "#21222c",
      overrides = {
        -- Snacks links its window backgrounds to NormalFloat. Keeping these
        -- backgrounds unset lets WezTerm's opacity show through consistently.
        WinSeparator = { fg = "#44475a" },
        NormalFloat = { bg = "NONE" },
        FloatBorder = { fg = "#6272a4", bg = "NONE" },
        -- Dracula orange, not its purple: the accent role is warm in both modes
        -- now, matching `[ui].accent` in ~/.config/herdr/config.toml. 8.36:1 here,
        -- up from 5.90:1.
        FloatTitle = { fg = "#ffb86c", bg = "NONE", bold = true },

        Pmenu = { bg = "#21222c", fg = "#f8f8f2" },
        PmenuSel = { bg = "#44475a", bold = true },

        CursorLine = { bg = "#44475a" },
        CursorLineNr = { fg = "#ffb86c", bold = true },
        LineNr = { fg = "#6272a4" },

        -- Bracket-depth palette, shared with the indent guides via the
        -- `rainbow` list in `lua/plugins/ui-color.lua`. Seven Dracula hues, no
        -- two adjacent steps closer than a full hue apart. `Blue` is Dracula's
        -- cyan (its actual blue, #6272a4, is the comment colour and vanishes),
        -- and `Pink` is a group of ours, not one of the plugin's stock seven.
        RainbowDelimiterRed = { fg = "#ff5555" },
        RainbowDelimiterOrange = { fg = "#ffb86c" },
        RainbowDelimiterYellow = { fg = "#f1fa8c" },
        RainbowDelimiterGreen = { fg = "#50fa7b" },
        RainbowDelimiterBlue = { fg = "#8be9fd" },
        RainbowDelimiterViolet = { fg = "#bd93f9" },
        RainbowDelimiterPink = { fg = "#ff79c6" },

        -- Syntax roles Dracula leaves collapsed. Every one of these is already
        -- distinct on the Latte side, so this is the dark theme catching up
        -- rather than a departure from the pairing.

        -- Punctuation was plain `Normal`, so a comma, a bracket and an
        -- identifier were the same colour; in a Go or Python file that is most
        -- of the screen. 5.49:1 on the Dracula background — recessive against
        -- the 13.36:1 foreground, still far above the 3.03:1 comment colour.
        ["@punctuation.bracket"] = { fg = "#98a0bd" },
        ["@punctuation.delimiter"] = { fg = "#98a0bd" },

        -- Field *access* was Dracula's constant purple, which made `cfg.Name`
        -- read as a number and disagree with the `Name string` that declares it
        -- (treesitter captures the declaration as `@variable.member`, orange).
        ["@property"] = { fg = "#ffb86c" },
        -- A JSON key is a label, not a field access. Cyan keeps it clear of the
        -- yellow values and the purple numbers, which it shared before.
        ["@property.json"] = { fg = "#8be9fd" },

        -- Parameters shared orange with fields and module names. Italic is
        -- Dracula's own published treatment for them, and it picks up Python's
        -- `self`/`cls` in the signature as a bonus.
        ["@variable.parameter"] = { fg = "#ffb86c", italic = true },
        -- `self` in the body was indistinguishable from a literal `3`.
        ["@variable.builtin"] = { fg = "#bd93f9", italic = true },
        -- Docstrings were exactly a string. Same hue, italic like a comment.
        ["@string.documentation"] = { fg = "#f1fa8c", italic = true },

        DiagnosticUnderlineError = { undercurl = true, sp = "#ff5555" },
        DiagnosticUnderlineWarn = { undercurl = true, sp = "#f1fa8c" },
        DiagnosticUnderlineInfo = { undercurl = true, sp = "#8be9fd" },
        DiagnosticUnderlineHint = { undercurl = true, sp = "#50fa7b" },
        DiagnosticUnderlineOk = { undercurl = true, sp = "#50fa7b" },
      },
    },
  },

  -- LazyVim already installs catppuccin (lazy, with its integration list and
  -- undercurl LSP styles). This only pins the flavour and the handful of groups
  -- that have to differ from the dark side.
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "latte",
      background = { light = "latte", dark = "mocha" },
      -- Opaque, unlike the Dracula side. WezTerm runs light mode at opacity 1.0
      -- precisely because blur lifts a near-white background's luminance and eats
      -- the text contrast; a transparent editor on top would undo that.
      transparent_background = false,
      show_end_of_buffer = false,
      styles = { comments = { "italic" } },
      -- Redefine the palette rather than restating these two in every highlight
      -- group that happens to use them: `color_overrides` feeds the whole theme,
      -- so anything deriving from `text` or `subtext0` moves with them.
      color_overrides = {
        latte = vim.tbl_extend("error", {
          text = latte.text,
          subtext0 = latte.subtext0,
        }, latte_syntax),
      },
      -- Deep-merged into LazyVim's integration list. Supplies six of the seven
      -- `RainbowDelimiter*` groups from Latte's own palette; `Pink` is ours and
      -- is defined below.
      integrations = { rainbow_delimiters = true },
      -- Keyed by flavour, not `custom_highlights` (which is an alias for
      -- `highlight_overrides.all`): these are hand-picked Latte values and would
      -- otherwise be painted over Mocha too if it ever loaded.
      highlight_overrides = {
        latte = {
          -- Floats invert the dark-mode treatment: there they are transparent and
          -- read as a hole in the canvas, here they need their own opaque fill to
          -- lift off a bright background. `mantle` is one luminance step down from
          -- `base`, which is enough separation without drawing a box.
          NormalFloat = { bg = latte.mantle },
          FloatBorder = { fg = latte.overlay1, bg = latte.mantle },
          FloatTitle = { fg = latte.accent, bg = latte.mantle, bold = true },

          Pmenu = { bg = latte.mantle, fg = latte.text },
          PmenuSel = { bg = latte.surface1, bold = true },

          -- Split borders want ~3:1 to read as structure. Latte's `surface`
          -- shades sit near 1.8:1 on `base` and disappear.
          WinSeparator = { fg = latte.overlay0 },

          -- `surface0` rather than a tint of `base`: a light cursorline needs a
          -- bigger luminance delta than a dark one to register at all.
          CursorLine = { bg = latte.surface0 },
          CursorLineNr = { fg = latte.accent, bold = true },
          LineNr = { fg = latte.overlay0 },
          Comment = { fg = latte.subtext0, italic = true },

          -- The seventh step of the bracket-depth rotation; the other six come
          -- from the `rainbow_delimiters` integration above.
          RainbowDelimiterPink = { fg = latte.pink },
        },
      },
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      -- A function, so the first colorscheme already matches whatever
      -- `background` startup settled on (Neovim queries the terminal via OSC 11,
      -- and `~/.config/theme/apply-theme` pushes the mode explicitly).
      --
      -- LazyVim *calls* a function `colorscheme` and discards the result, so this
      -- has to apply the scheme itself rather than just name it.
      colorscheme = function()
        vim.cmd.colorscheme(scheme_for_background())
      end,
    },
    -- The runtime switch, driven by `~/.config/theme/apply-theme` over Neovim's
    -- RPC socket. It is a colorscheme change that happens to move `background`
    -- with it, not the reverse: setting `background` alone cannot work, because
    -- Dracula re-sources itself and forces the option back to "dark" whenever
    -- anything sets it to "light", so the editor would flicker and revert.
    init = function()
      vim.api.nvim_create_user_command("ThemeMode", function(cmd)
        local want = schemes[cmd.args]
        if not want then
          return vim.notify("ThemeMode: expected dark or light", vim.log.levels.ERROR)
        end
        if want == vim.g.colors_name then
          return
        end
        -- Before the scheme, not after. Catppuccin re-derives its flavour from
        -- `background` when asked to reload the flavour it already has, so
        -- `:colorscheme catppuccin-latte` while `background` still says "dark"
        -- silently yields Mocha. Dracula resets the option on its way in, which
        -- is what makes the dark direction correct too.
        vim.o.background = cmd.args
        local ok, err = pcall(vim.cmd.colorscheme, want)
        if not ok then
          vim.notify(("ThemeMode: could not load %s: %s"):format(want, err), vim.log.levels.WARN)
        end
      end, {
        nargs = 1,
        complete = function()
          return { "dark", "light" }
        end,
        desc = "Switch the editor between the dark and light colorschemes",
      })
    end,
  },
}
