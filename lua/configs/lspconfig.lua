require("nvchad.configs.lspconfig").defaults()

-- inlay hint settings shared by TS and JS
local inlay = {
  parameterNames = { enabled = "literals" },
  parameterTypes = { enabled = true },
  variableTypes = { enabled = true },
  propertyDeclarationTypes = { enabled = true },
  functionLikeReturnTypes = { enabled = true },
  enumMemberValues = { enabled = true },
}

-- TypeScript/JavaScript via vtsls (VSCode's TS engine, great for Next.js)
vim.lsp.config("vtsls", {
  settings = {
    vtsls = { autoUseWorkspaceTsdk = true }, -- use the project's TypeScript version
    typescript = {
      updateImportsOnFileMove = { enabled = "always" },
      suggest = { completeFunctionCalls = true },
      inlayHints = inlay,
    },
    javascript = {
      updateImportsOnFileMove = { enabled = "always" },
      suggest = { completeFunctionCalls = true },
      inlayHints = inlay,
    },
  },
})

-- Tailwind: completion/hover/lints inside cn(), cva(), clsx()…
vim.lsp.config("tailwindcss", {
  settings = {
    tailwindCSS = {
      classFunctions = { "cn", "cva", "cx", "clsx", "tw", "twMerge" },
    },
  },
})

-- ESLint: diagnostics + fixes; leave formatting to Prettier
vim.lsp.config("eslint", {
  settings = { format = false },
})

vim.lsp.config("emmet_language_server", {
  filetypes = { "html", "css", "scss", "javascriptreact", "typescriptreact" },
})

-- merges on top of NvChad's own lua_ls settings
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

-- NOTE: no rust_analyzer here, rustaceanvim owns Rust (avoids 2 clients).
-- NOTE: no tsserver, it was renamed ts_ls; vtsls is used instead.
vim.lsp.enable {
  "vtsls",
  "tailwindcss",
  "eslint",
  "emmet_language_server",
  "html",
  "cssls",
  "jsonls",
  "pyright",
  "gopls",
  "taplo", -- TOML (Cargo.toml schema validation)
}
