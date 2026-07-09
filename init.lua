-- Neovim configuration — entry point.
--
-- Originally kickstart.nvim, reorganized into focused modules:
--   lua/config/   core editor settings (options, keymaps, autocmds, plugin manager)
--   lua/plugins/  one file per plugin / feature area, loaded automatically
--
-- Run `:checkhealth` if something looks off.

-- Cache compiled Lua modules for a faster startup.
vim.loader.enable()

-- Leader keys — must be set before any plugin or keymap that uses <leader>.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if your terminal uses a patched Nerd Font (enables icons).
vim.g.have_nerd_font = false

-- Core editor configuration.
require 'config.options'
require 'config.keymaps'
require 'config.autocmds'
require 'config.pack' -- must precede plugin modules (registers build hooks)

-- Plugins. The listed modules load first, in this order; any other file
-- dropped into lua/plugins/ is picked up automatically afterwards.
require('config.util').require_dir('plugins', {
  'ui',
  'telescope',
  'lsp',
  'formatting',
  'completion',
  'treesitter',
})

-- The line below is a modeline. See `:help modeline`.
-- vim: ts=2 sts=2 sw=2 et
