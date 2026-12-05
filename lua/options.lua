require "nvchad.options"

local o = vim.o
o.relativenumber = true -- relative numbers, absolute on cursor line
o.scrolloff = 8
o.sidescrolloff = 8
o.cursorline = true
o.cursorlineopt = "both"
o.updatetime = 250 -- snappier diagnostics
o.splitright = true
o.splitbelow = true
o.smoothscroll = true
o.confirm = true -- ask to save instead of erroring

-- search
o.ignorecase = true
o.smartcase = true     -- case-sensitive only if the pattern has capitals
o.inccommand = "split" -- live preview of :s substitutions

-- persistent undo across sessions
o.undofile = true
o.undolevels = 10000
