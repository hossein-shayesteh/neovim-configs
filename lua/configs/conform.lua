-- prettierd (daemon, ~instant) first, plain prettier as fallback
local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
  formatters_by_ft = {
    lua = { "stylua" },
    rust = { "rustfmt", lsp_format = "fallback" },
    toml = { "taplo" },
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    html = prettier,
    css = prettier,
    scss = prettier,
    json = prettier,
    jsonc = prettier,
    yaml = prettier,
    markdown = prettier,
    graphql = prettier,
    python = { "isort", "black" },
    go = { "goimports" },
  },
  format_on_save = {
    timeout_ms = 1500,
    lsp_format = "fallback",
  },
}
