-- Small shared helpers used across the config.

local M = {}

--- Expand "owner/name" into a full GitHub URL for `vim.pack.add`.
---@param repo string
---@return string
function M.gh(repo) return 'https://github.com/' .. repo end

--- Require every `*.lua` module inside `lua/<dir>/` (skipping `init.lua`).
--- Modules listed in `priority` load first, in that order; the rest follow
--- alphabetically. Drop a new file into the folder and it is picked up
--- automatically on the next start — no manual `require` needed.
---@param dir string          Module path under `lua/`, e.g. 'plugins'.
---@param priority? string[]  Module names to load first, e.g. { 'ui', 'lsp' }.
function M.require_dir(dir, priority)
  local seen, ordered = {}, {}
  for _, name in ipairs(priority or {}) do
    ordered[#ordered + 1] = name
    seen[name] = true
  end

  local rest = {}
  local root = vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', (dir:gsub('%.', '/')))
  for entry, kind in vim.fs.dir(root, { follow = true }) do
    local name = entry:match '^(.+)%.lua$'
    if name and name ~= 'init' and (kind == 'file' or kind == 'link') and not seen[name] then rest[#rest + 1] = name end
  end
  table.sort(rest)
  vim.list_extend(ordered, rest)

  for _, name in ipairs(ordered) do
    require(dir .. '.' .. name)
  end
end

return M
