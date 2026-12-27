local config = vim.env.NIXFORGE_NVIM_CONFIG
vim.opt.runtimepath:prepend(config)
vim.opt.runtimepath:append(config .. '/after')

-- Keep remote plugin hosts independent of the user's PATH.
for _, host in ipairs({ 'python', 'python3', 'node', 'perl', 'ruby' }) do
  vim.g['loaded_' .. host .. '_provider'] = 0
end

dofile(config .. '/init.lua')
