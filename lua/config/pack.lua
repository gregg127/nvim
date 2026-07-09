-- Build hooks for `vim.pack`-managed plugins.
--
-- `vim.pack` is Neovim's built-in plugin manager. Plugins are declared with
-- `vim.pack.add { ... }` throughout lua/plugins/. A few need a build step once
-- they are installed or updated, which is wired up here so it happens
-- automatically. This module must load before any `vim.pack.add` call.
--
-- Handy commands:
--   :lua vim.pack.update()                          update all plugins
--   :lua vim.pack.update(nil, { offline = true })   inspect pending updates
-- See `:help vim.pack` and `:help vim.pack-events`.

local function run_build(name, cmd, cwd)
  local result = vim.system(cmd, { cwd = cwd }):wait()
  if result.code ~= 0 then
    local output = (result.stderr and result.stderr ~= '') and result.stderr or result.stdout
    if not output or output == '' then output = 'No output from build command.' end
    vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('config-pack-build', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
      run_build(name, { 'make' }, ev.data.path)
    elseif name == 'LuaSnip' and vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then
      run_build(name, { 'make', 'install_jsregexp' }, ev.data.path)
    elseif name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
    end
  end,
})
