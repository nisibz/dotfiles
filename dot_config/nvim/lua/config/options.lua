-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local opt = vim.opt

-- A little more context around the cursor (LazyVim default is 4)
opt.scrolloff = 8

-- Pick up changes made outside Neovim (other terminals, scripts, agents)
opt.autoread = true

-- Silence warnings for language providers this setup does not use
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0
