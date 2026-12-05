return {
  -- ── LSP ────────────────────────────────────────────────────────────
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Auto-install LSP servers, formatters and debug adapters in one list
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    event = "VeryLazy",
    opts = {
      ensure_installed = {
        -- web
        "vtsls",
        "tailwindcss-language-server",
        "eslint-lsp",
        "emmet-language-server",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        "prettierd",
        -- lua
        "lua-language-server",
        "stylua",
        -- rust debugging (rust-analyzer itself: install via rustup)
        "codelldb",
        -- toml
        "taplo",
        -- python
        "pyright",
        "black",
        "isort",
        -- go
        "gopls",
        "goimports",
      },
    },
  },

  -- ── Formatting ─────────────────────────────────────────────────────
  -- Manual format: NvChad's <leader>fm
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "ConformInfo" },
    opts = function()
      return require "configs.conform"
    end,
  },

  -- ── Rust ───────────────────────────────────────────────────────────
  {
    "mrcjkb/rustaceanvim",
    version = "^8", -- works on nvim 0.11+; use "^9" only if you're on 0.12+
    lazy = false,   -- the plugin lazy-loads itself via ftplugin
    init = function()
      -- must be set BEFORE the plugin loads (init, not config!)
      vim.g.rustaceanvim = {
        server = {
          on_attach = function(_, bufnr)
            local function map(lhs, rhs, desc)
              vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
            end
            map("K", function() vim.cmd.RustLsp { "hover", "actions" } end, "Rust hover actions")
            map("<leader>ca", function() vim.cmd.RustLsp "codeAction" end, "Rust grouped code action")
            map("<leader>rr", function() vim.cmd.RustLsp "runnables" end, "Rust runnables")
            map("<leader>rt", function() vim.cmd.RustLsp "testables" end, "Rust testables")
            map("<leader>rd", function() vim.cmd.RustLsp "debuggables" end, "Rust debuggables")
            map("<leader>rm", function() vim.cmd.RustLsp "expandMacro" end, "Rust expand macro")
            map("<leader>re", function() vim.cmd.RustLsp "explainError" end, "Rust explain error")
            map("<leader>rc", function() vim.cmd.RustLsp "openCargo" end, "Rust open Cargo.toml")
            map("<leader>rj", function() vim.cmd.RustLsp "joinLines" end, "Rust join lines")
          end,
          default_settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true },
              check = { command = "clippy" },
              procMacro = { enable = true },
              files = { excludeDirs = { ".git", "target", "node_modules" } },
            },
          },
        },
        -- no dap block needed: codelldb installed via Mason is auto-detected,
        -- and rust debug configs are auto-registered with nvim-dap
      }
    end,
  },

  -- ── Debugging (DAP + UI in one lazy-loaded spec) ───────────────────
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      {
        "rcarriga/nvim-dap-ui",
        dependencies = { "nvim-neotest/nvim-nio" },
        opts = {
          layouts = {
            {
              elements = {
                { id = "scopes",      size = 0.25 },
                { id = "breakpoints", size = 0.15 },
                { id = "stacks",      size = 0.15 },
                { id = "watches",     size = 0.15 },
              },
              position = "right",
              size = 0.3,
            },
            {
              elements = {
                { id = "repl",    size = 0.5 },
                { id = "console", size = 0.5 },
              },
              position = "bottom",
              size = 0.2,
            },
          },
        },
      },
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end,                        desc = "DAP breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input "Condition: ") end, desc = "DAP conditional breakpoint" },
      { "<leader>dc", function() require("dap").continue() end,                                 desc = "DAP continue" },
      { "<leader>di", function() require("dap").step_into() end,                                desc = "DAP step into" },
      { "<leader>do", function() require("dap").step_out() end,                                 desc = "DAP step out" },
      { "<leader>dO", function() require("dap").step_over() end,                                desc = "DAP step over" },
      { "<leader>dt", function() require("dap").terminate() end,                                desc = "DAP terminate" },
      { "<leader>du", function() require("dapui").toggle() end,                                 desc = "DAP UI toggle" },
      { "<leader>de", function() require("dapui").eval() end,                                   mode = { "n", "v" },                desc = "DAP eval" },
    },
    config = function()
      local dap, dapui = require "dap", require "dapui"
      -- open the UI automatically, but do NOT auto-close on exit/terminate:
      -- you want to read the output after a crash. Close manually with <leader>du.
      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
    end,
  },

  -- ── Cargo.toml dependency management ───────────────────────────────
  -- Uses crates.nvim's in-process LSP (completion/hover/code actions via your
  -- existing cmp-nvim-lsp source), so no manual nvim-cmp source is needed.
  {
    "saecki/crates.nvim",
    tag = "stable",
    event = { "BufRead Cargo.toml" },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
      popup = { border = "rounded" },
    },
  },

  -- ── Telescope ──────────────────────────────────────────────────────
  -- No custom `config`: NvChad's config runs and loads `extensions_list`
  -- (lazy appends "fzf" to NvChad's themes/terms).
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable "make" == 1
        end,
      },
    },
    opts = {
      extensions_list = { "fzf" },
      extensions = {
        fzf = {
          fuzzy = true,
          override_generic_sorter = true,
          override_file_sorter = true,
          case_mode = "smart_case",
        },
      },
    },
  },

  -- ── Treesitter ─────────────────────────────────────────────────────
  -- Verify with :checkhealth nvim-treesitter that these actually install.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "lua", "luadoc", "printf", "vim", "vimdoc",
        "rust", "toml",
        "javascript", "typescript", "tsx", "html", "css", "json", "yaml",
        "graphql", "markdown", "markdown_inline", "regex", "bash",
        "python", "go",
      },
    },
  },

  -- ── Web dev quality-of-life ────────────────────────────────────────
  -- auto-close/rename JSX & HTML tags: <div> → <div></div>, ciw renames both
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = true,
      },
    },
  },

  -- inline color previews incl. Tailwind classes. NvChad ships the original
  -- colorizer under the same plugin name, so disable it and register the fork
  -- under a different name to avoid a clash.
  { "NvChad/nvim-colorizer.lua", enabled = false },
  {
    "catgoose/nvim-colorizer.lua",
    name = "colorizer-fork",
    event = "BufReadPre",
    opts = {
      options = {
        parsers = {
          css = true,
          names = { enable = false },
          tailwind = { enable = true, lsp = true },
        },
      },
    },
  },

  -- ═══ Additions ═════════════════════════════════════════════════════

  -- surround: ys{motion}{char}, ds{char}, cs{old}{new}
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    opts = {},
  },

  -- fast motion: s + 2 chars to jump anywhere on screen
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end,              desc = "Flash jump" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash treesitter" },
      { "r", mode = "o",               function() require("flash").remote() end,            desc = "Flash remote" },
      { "R", mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Flash treesitter search" },
    },
  },

  -- diagnostics / symbols / quickfix list (prefix <leader>T to avoid NvChad's <leader>x)
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>Tt", "<cmd>Trouble diagnostics toggle<cr>",              desc = "Trouble workspace diagnostics" },
      { "<leader>Tb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Trouble buffer diagnostics" },
      { "<leader>Ts", "<cmd>Trouble symbols toggle focus=false<cr>",      desc = "Trouble symbols" },
      { "<leader>Tl", "<cmd>Trouble loclist toggle<cr>",                  desc = "Trouble location list" },
      { "<leader>Tq", "<cmd>Trouble qflist toggle<cr>",                   desc = "Trouble quickfix list" },
    },
  },

  -- git workflow (requires the `lazygit` binary for LazyGit)
  {
    "kdheepak/lazygit.nvim",
    cmd = { "LazyGit", "LazyGitCurrentFile", "LazyGitFilter" },
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>gg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
    },
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>",          desc = "Diffview open" },
      { "<leader>gD", "<cmd>DiffviewClose<cr>",         desc = "Diffview close" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history" },
    },
  },

  -- edit the filesystem like a buffer (nvim-tree stays the default explorer)
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory (Oil)" },
    },
    opts = {
      default_file_explorer = false,
      view_options = { show_hidden = true },
    },
  },

  -- harpoon: pin a few files and jump between them instantly
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup()
    end,
    keys = {
      { "<leader>a", function() require("harpoon"):list():add() end,     desc = "Harpoon add file" },
      {
        "<leader>H",
        function()
          local h = require "harpoon"; h.ui:toggle_quick_menu(h:list())
        end,
        desc = "Harpoon menu"
      },
      { "<A-1>",     function() require("harpoon"):list():select(1) end, desc = "Harpoon file 1" },
      { "<A-2>",     function() require("harpoon"):list():select(2) end, desc = "Harpoon file 2" },
      { "<A-3>",     function() require("harpoon"):list():select(3) end, desc = "Harpoon file 3" },
      { "<A-4>",     function() require("harpoon"):list():select(4) end, desc = "Harpoon file 4" },
    },
  },

  -- highlight TODO/FIXME/NOTE and search them
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t",         function() require("todo-comments").jump_next() end, desc = "Next TODO" },
      { "[t",         function() require("todo-comments").jump_prev() end, desc = "Prev TODO" },
      { "<leader>st", "<cmd>TodoTelescope<cr>",                            desc = "Search TODOs" },
    },
  },
}
