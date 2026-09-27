return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        python = { "ruff_format" },
        json = { "prettierd" },
        yaml = { "prettierd" },
        html = { "prettierd" },
        typescript = { "prettierd" },
        -- lists are replaced, not merged, so repeat what lazyvim's lang.markdown extra sets
        markdown = { "prettierd", "markdownlint-cli2", "markdown-toc" },
        xml = { "xmlformatter" },
        http = { "kulala-fmt" },
      },
    },
  },
}
