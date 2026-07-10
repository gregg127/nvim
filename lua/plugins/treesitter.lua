-- Treesitter — syntax-aware highlighting, indentation and folds.
-- Parsers install on demand: opening a filetype auto-installs its parser.
-- See `:help nvim-treesitter-intro`.

local gh = require('config.util').gh

vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

-- Parsers to install up front.
require('nvim-treesitter').install { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }

---@param buf integer
---@param language string
local function try_attach(buf, language)
  -- The auto-install path runs this in an async callback, by which point the
  -- buffer may have been deleted (:bd) while the parser downloaded.
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if not vim.treesitter.language.add(language) then return end
  vim.treesitter.start(buf, language)

  -- Treesitter-based folds (opt-in):
  -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  -- vim.wo.foldmethod = 'expr'

  -- Use treesitter indentation when the parser provides an indents query.
  if vim.treesitter.query.get(language, 'indents') ~= nil then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
end

local available_parsers = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('config-treesitter', { clear = true }),
  callback = function(args)
    local buf, filetype = args.buf, args.match
    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end

    local installed = require('nvim-treesitter').get_installed 'parsers'
    if vim.tbl_contains(installed, language) then
      try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      -- Auto-install a known parser, then attach once it's ready.
      require('nvim-treesitter').install(language):await(function() try_attach(buf, language) end)
    else
      -- Parser may exist outside nvim-treesitter; try attaching anyway.
      try_attach(buf, language)
    end
  end,
})
