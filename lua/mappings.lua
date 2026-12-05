require "nvchad.mappings"

local map = vim.keymap.set

-- NOTE: `;` shadows "repeat last f/t motion" (flash.nvim's f/t repeat or `,` still works)
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })

-- move selections up/down, keep selection when indenting
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<", "<gv")
map("v", ">", ">gv")

-- keep the cursor centered when paging / searching
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centered)" })

-- diagnostics
map("n", "[d", function() vim.diagnostic.jump { count = -1, float = true } end, { desc = "Prev diagnostic" })
map("n", "]d", function() vim.diagnostic.jump { count = 1, float = true } end, { desc = "Next diagnostic" })

-- inlay hints (Rust type hints, TS parameter hints)
map("n", "<leader>ih", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

-- organize imports (TS/JS via vtsls)
map("n", "<leader>oi", function()
  vim.lsp.buf.code_action { context = { only = { "source.organizeImports" } }, apply = true }
end, { desc = "Organize imports" })

-- NOTE: formatting is <leader>fm (NvChad default, uses conform). No <leader>f here,
-- a bare <leader>f would make every <leader>f* mapping wait for timeoutlen.
