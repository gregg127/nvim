-- Formatting via conform.nvim. Format manually with <leader>f; enable
-- format-on-save per filetype in `enabled_filetypes` below.

local gh = require('config.util').gh

vim.pack.add { gh 'stevearc/conform.nvim' }

-- Prettier for all the web-ish filetypes: prefer the daemon, fall back to the
-- plain binary. Shared table reused across every prettier-handled filetype.
local prettier = { 'prettierd', 'prettier', stop_after_first = true }

require('conform').setup {
  notify_on_error = false,
  format_on_save = function(bufnr)
    local enabled_filetypes = {
      -- Set a filetype to true to also format it automatically on save.
      -- lua = true,
      -- python = true,
    }
    if enabled_filetypes[vim.bo[bufnr].filetype] then return { timeout_ms = 500 } end
  end,
  -- Use configured external formatters, falling back to the LSP.
  default_format_opts = { lsp_format = 'fallback' },
  -- Formatters are installed by Mason (see plugins/lsp.lua `ensure_installed`).
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'isort', 'black' }, -- imports sorted first, then formatted

    -- Prettier-handled filetypes.
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    vue = prettier,
    css = prettier,
    scss = prettier,
    less = prettier,
    html = prettier,
    json = prettier,
    jsonc = prettier,
    graphql = prettier,
    yaml = prettier,
    markdown = prettier,

    -- Shell.
    sh = { 'beautysh' },
    bash = { 'beautysh' },
    zsh = { 'beautysh' },

    -- Misc.
    dockerfile = { 'dockerfmt' },
    tex = { 'tex-fmt' },
    nginx = { 'nginxfmt' },
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>f', function() require('conform').format { async = true } end, { desc = '[F]ormat buffer' })
