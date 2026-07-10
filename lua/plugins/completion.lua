-- Autocompletion (blink.cmp) and snippets (LuaSnip).
-- Default keymap: <C-y> accept, <C-space> open menu/docs, <C-n>/<C-p> cycle.
-- See `:help blink-cmp-config-keymap` and `:help ins-completion`.

local gh = require('config.util').gh

-- Snippet engine. Version-pinned via a git tag range; see `:help vim.version.range()`.
vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
require('luasnip').setup {}

-- Premade snippets for many languages (opt-in):
-- vim.pack.add { gh 'rafamadriz/friendly-snippets' }
-- require('luasnip.loaders.from_vscode').lazy_load()

vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
require('blink.cmp').setup {
  -- 'default' mirrors built-in completion; other presets: 'super-tab', 'enter', 'none'.
  keymap = { preset = 'default' },
  appearance = { nerd_font_variant = 'mono' },
  completion = {
    -- Set auto_show = true to pop documentation open automatically.
    documentation = { auto_show = false, auto_show_delay_ms = 500 },
  },
  sources = { default = { 'lsp', 'path', 'snippets' } },
  snippets = { preset = 'luasnip' },
  -- Lua matcher by default; 'prefer_rust_with_warning' downloads a faster binary.
  fuzzy = { implementation = 'lua' },
  signature = { enabled = true },
}

-- Advertise blink's completion capabilities to every LSP server. Registered
-- globally via the '*' config so it applies no matter the module load order:
-- blink loads after plugins/lsp.lua, so servers can't read this at their own
-- load time. Without it, auto-import (additionalTextEdits) and server snippets
-- silently degrade. See `:help vim.lsp.config`.
vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
