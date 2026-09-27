-- Pin the toolchains explicitly.
--
-- LazyVim's extras already declare most of these indirectly (via
-- mason-lspconfig, conform, nvim-lint), but in practice several never got
-- installed, leaving Go with no LSP and a silently no-op `<leader>cf` for
-- json/yaml/html/typescript/markdown/xml/http. Listing them here makes a
-- fresh machine reproducible rather than relying on that indirection.
--
-- The npm-backed entries need node/npm on PATH (`brew install node`).
--
-- `ensure_installed` is safe to declare as a plain list: LazyVim's mason spec
-- sets `opts_extend = { "ensure_installed" }`, so this appends to the entries
-- from LazyVim and its extras instead of replacing them.
return {
  "mason-org/mason.nvim",
  opts = {
    ensure_installed = {
      -- go
      "gopls",
      "goimports",
      "gofumpt",
      "delve",

      -- python (lang.python default LSP; ruff comes from the extra)
      "basedpyright",

      -- formatters referenced by lua/plugins/conform.lua
      "prettierd", -- json, yaml, html, typescript, markdown
      "markdownlint-cli2", -- markdown
      "markdown-toc", -- markdown
      "xmlformatter", -- xml
      "kulala-fmt", -- http

      -- language servers
      "json-lsp",
    },
  },
}
