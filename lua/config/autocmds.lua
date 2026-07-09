-- Autocommands. See `:help lua-guide-autocommands`.

local function augroup(name) return vim.api.nvim_create_augroup('config-' .. name, { clear = true }) end

-- Teach Neovim to recognise nginx config files (stock Neovim doesn't), so the
-- `nginxfmt` formatter wired up in plugins/formatting.lua actually applies.
vim.filetype.add {
  filename = { ['nginx.conf'] = 'nginx' },
  pattern = {
    ['.*/nginx/.*%.conf'] = 'nginx',
    ['.*/nginx/sites%-available/.*'] = 'nginx',
    ['.*/nginx/sites%-enabled/.*'] = 'nginx',
  },
}

-- Briefly highlight yanked text. Try it with `yap`.
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = augroup 'highlight-yank',
  callback = function() vim.hl.on_yank() end,
})

-- Jump to the last cursor position when reopening a file.
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Restore last cursor position',
  group = augroup 'last-position',
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then pcall(vim.api.nvim_win_set_cursor, 0, mark) end
  end,
})

-- Create missing parent directories when writing a file.
vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Auto-create parent directories on save',
  group = augroup 'auto-mkdir',
  callback = function(args)
    if args.match:find '://' then return end -- skip virtual paths (oil://, fugitive://, ...)
    local dir = vim.fn.fnamemodify(args.match, ':p:h')
    if vim.fn.isdirectory(dir) == 0 then vim.fn.mkdir(dir, 'p') end
  end,
})

-- Keep splits balanced when the terminal window is resized.
vim.api.nvim_create_autocmd('VimResized', {
  desc = 'Equalize splits on resize',
  group = augroup 'resize-splits',
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd 'tabdo wincmd ='
    vim.cmd('tabnext ' .. tab)
  end,
})

-- Close utility / throwaway windows with `q`.
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Close utility windows with q',
  group = augroup 'quick-close',
  pattern = { 'help', 'qf', 'man', 'checkhealth', 'lspinfo', 'startuptime', 'query' },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<CR>', { buffer = args.buf, silent = true, desc = 'Close window' })
  end,
})

-- Smart line numbers: absolute in insert mode / unfocused windows,
-- hybrid (relative) everywhere else. Only touches windows that show numbers.
local number_group = augroup 'auto-number'
vim.api.nvim_create_autocmd({ 'BufEnter', 'FocusGained', 'InsertLeave', 'WinEnter' }, {
  desc = 'Enable relative numbers',
  group = number_group,
  callback = function()
    if vim.wo.number and vim.api.nvim_get_mode().mode ~= 'i' then vim.wo.relativenumber = true end
  end,
})
vim.api.nvim_create_autocmd({ 'BufLeave', 'FocusLost', 'InsertEnter', 'WinLeave' }, {
  desc = 'Disable relative numbers',
  group = number_group,
  callback = function()
    if vim.wo.number then vim.wo.relativenumber = false end
  end,
})
