local config = vim.env.NIXFORGE_NVIM_CONFIG
local pack = vim.env.NIXFORGE_NVIM_PACK
vim.opt.packpath:prepend(pack)
vim.opt.runtimepath:prepend(pack)
vim.opt.runtimepath:prepend(config)
vim.opt.runtimepath:append(config .. '/after')
vim.env.NIXFORGE_NVIM_OPT = pack .. '/pack/nixforge/opt'

-- Extend this interpreter's search paths without changing child processes.
if vim.env.NIXFORGE_LUA_PATH then
  package.path = vim.env.NIXFORGE_LUA_PATH .. ';' .. package.path
  package.cpath = vim.env.NIXFORGE_LUA_CPATH .. ';' .. package.cpath
end

-- Keep remote plugin hosts independent of the user's PATH.
for _, host in ipairs({ 'python', 'python3', 'node', 'perl', 'ruby' }) do
  vim.g['loaded_' .. host .. '_provider'] = 0
end

dofile(config .. '/init.lua')
