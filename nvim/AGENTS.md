# Neovim configuration instructions

This is a personal Neovim configuration based on the LazyVim starter. `init.lua` should only load `config.lazy`; put configuration in the existing `lua/` structure.

## Layout and conventions

- `lua/config/lazy.lua` bootstraps lazy.nvim and imports user specs from `lua/plugins/`. `defaults.lazy = false` is intentional, so user plugins are eager unless a spec explicitly sets `lazy = true`.
- Put options, keymaps, and autocommands in `lua/config/options.lua`, `keymaps.lua`, and `autocmds.lua`; do not add them to `init.lua`.
- Each `lua/plugins/*.lua` file is auto-imported as a lazy.nvim spec. Use these files to add plugins or override/disable LazyVim plugins.
- `lazyvim.json` contains LazyVim extras. Do not hand-edit its migration markers unless necessary.
- Commit `lazy-lock.json` changes alongside plugin updates.
- `.neoconf.json` enables Neovim/plugin API resolution for `lua_ls`.

## Preserve intentional behavior

- Global autoformat is disabled in `options.lua`. Do not re-enable it without asking the user.
- Insert-mode `jk` maps to `<Esc>`.
- `lua/plugins/dap.lua` intentionally prevents dap-ui from opening and closing automatically. Preserve manual opening through `<leader>ds` and keep LazyVim's default Session mapping disabled.
- Formatter mappings live in `lua/plugins/conform.lua`; Mason must provide the configured tools.
- The fzf-lua files picker intentionally shows dotfiles and gitignored files with `hidden = true` and `git_ignore = false`.
- The colorscheme is a pair: `dark`→`dracula`, `light`→`catppuccin-latte`, defined in `lua/plugins/colorscheme.lua` and matching `~/.config/wezterm/wezterm.lua` and `~/.config/herdr/config.toml`. Switch with `:ThemeMode {dark|light}`, which `~/.config/theme/apply-theme` drives over the RPC socket. Do not switch by setting `background`: Dracula forces that option back to `dark` and Catppuccin re-derives its flavour from it, so a bare `set background=light` reverts or yields Mocha. `ThemeMode` sets `background` before the scheme for those reasons; keep that order. The light side departs from stock Latte on `text` `#2e3145`, `subtext0` `#494c66` and `accent` `#c2410c`, applied through catppuccin's `color_overrides`. Those three plus the warm dark accent `#ffb86c` are shared with `~/.config/herdr/config.toml`; keep both in sync.
- `latte_syntax` in `lua/plugins/colorscheme.lua` darkens nine catppuccin roles (`peach`, `yellow`, `green`, `lavender`, `blue`, `sky`, `maroon`, `teal`, `pink`) to 4.5:1 on `base`, keeping each hue and saturation. It is applied through `color_overrides`, so derived groups and the catppuccin-built `RainbowDelimiter*` groups follow. These are editor-only: do not mirror them into `~/.config/herdr/config.toml`, which only shares `text`, `subtext0` and `accent`.
- Dracula carries syntax overrides for `@punctuation.bracket`, `@punctuation.delimiter`, `@property`, `@property.json`, `@variable.parameter`, `@variable.builtin` and `@string.documentation`, because those roles collapse into other colours in stock Dracula. Catppuccin already distinguishes them, so the light side has no equivalent block. Check Latte before adding a dark-side override.
- The seven `RainbowDelimiter*` groups are one shared depth palette used by `rainbow-delimiters.nvim` for brackets and by `snacks.indent` for indent guides and chunk brackets, wired together by the `rainbow` list in `lua/plugins/ui-color.lua`. Dracula defines all seven in its `overrides`; Latte gets six from catppuccin's `rainbow_delimiters` integration plus `RainbowDelimiterPink` in `highlight_overrides.latte`. `RainbowDelimiterCyan` is unused on purpose. Define any new group on both sides.
- Keep `rainbow-delimiters.nvim` eager. It attaches from a `FileType` autocmd, so lazy-loading it on `LazyFile` leaves the first opened buffer uncoloured.
- `lua/plugins/example.lua` is inactive sample documentation. Do not remove its early return or treat it as active configuration.

## Adding plugins

Add one plugin or related group per file under `lua/plugins/`. Override an existing LazyVim plugin with the same plugin name and either a deep-merged `opts` table or an `opts = function(_, opts)` callback for list mutation. Use `lua/plugins/example.lua` as the local reference for supported patterns.

## Validation and operations

- Run `stylua .` from this directory after Lua edits. The style is two-space indentation and a 120-column limit.
- Use `:Lazy` / `:Lazy sync` for plugins, `:LazyExtras` for extras, `:Mason` for tools, and `:ConformInfo` for formatter debugging.
- Restart Neovim after changing plugin specs.
