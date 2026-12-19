require "nvchad.options"

local o = vim.o
local opt = vim.opt

-- Global rounded borders for all floating windows (Neovim 0.11+)
o.winborder = "rounded"

-- Performance & ergonomics
o.updatetime = 200
o.timeoutlen = 300
o.swapfile = false
o.backup = false
o.writebackup = false
o.relativenumber = true
o.scrolloff = 8

-- Properly render markdown conceals for Obsidian/Notes
opt.conceallevel = 2
