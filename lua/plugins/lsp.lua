-- LSP — language servers give go-to-definition, references, completion,
-- diagnostics and more. Servers are installed with Mason and enabled below.
-- See `:help lsp` and `:help lsp-vs-treesitter`.

local gh = require('config.util').gh

-- Status notifications for LSP progress.
vim.pack.add { gh 'j-hui/fidget.nvim' }
require('fidget').setup {}

-- Buffer-local keymaps and behaviour applied whenever a server attaches.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode) vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc }) end

    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
    -- NOTE: declaration, not definition — in C this jumps to the header.
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- Highlight other references to the symbol under the cursor while it rests.
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
        end,
      })
    end

    -- Toggle inlay hints if the server provides them.
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
    end
  end,
})

-- Language servers to enable. Anything listed here is auto-installed by Mason.
-- See `:help lsp-config`.
---@type table<string, vim.lsp.Config>
local servers = {
  -- Add more servers here; each one is auto-installed by Mason and enabled.
  -- clangd = {},
  -- rust_analyzer = {},
  -- ts_ls = {},

  gopls = {}, -- Go
  texlab = {}, -- LaTeX
  html = {}, -- HTML (vscode-html-language-server)
  pylsp = {}, -- Python (python-lsp-server)
  docker_language_server = {}, -- Docker / Dockerfile / compose
  jdtls = {}, -- Java (basic; use nvim-jdtls for full project features)

  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false -- stylua handles formatting

      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
      end

      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
        runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
        workspace = {
          checkThirdParty = false,
          -- Scanning the full runtime is slow when editing your own config.
          -- See https://github.com/neovim/nvim-lspconfig/issues/3189
          library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
            '${3rd}/luv/library',
            '${3rd}/busted/library',
          }),
        },
      })
    end,
    ---@type lspconfig.settings.lua_ls
    settings = {
      Lua = { format = { enable = false } }, -- stylua handles formatting
    },
  },
}

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

require('mason').setup {}

-- Ensure the servers/tools above are installed. Run `:Mason` to manage them.
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  -- Formatters & linters (Mason installs them; wire into conform / nvim-lint as needed).
  'stylua', -- Lua formatter (used by conform)
  'prettier', -- JS/TS/CSS/HTML/JSON/YAML/Markdown formatter
  'prettierd', -- Prettier daemon (faster)
  'black', -- Python formatter
  'isort', -- Python import sorter
  'beautysh', -- Shell formatter
  'dockerfmt', -- Dockerfile formatter (used by conform)
  'tex-fmt', -- LaTeX formatter
  'nginx-config-formatter', -- nginx config formatter
  'markdownlint', -- Markdown linter (used by nvim-lint in plugins/lint.lua)
  'hadolint', -- Dockerfile linter (used by nvim-lint)
  'checkmake', -- Makefile linter
  'eslint_d', -- JS/TS linter daemon (used by nvim-lint)
  'jsonlint', -- JSON linter (used by nvim-lint)
  -- Note: the `bash` and `tidy` nvim-lint linters use the system binaries
  -- (/bin/bash, /usr/bin/tidy on macOS), so they are not installed by Mason.
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end
