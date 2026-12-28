if vim.env.NIXNVIM_LUA_PATH then
	package.path = vim.env.NIXNVIM_LUA_PATH .. ";" .. package.path
	package.cpath = vim.env.NIXNVIM_LUA_CPATH .. ";" .. package.cpath
end

for _, host in ipairs({ "python", "python3", "node", "perl", "ruby" }) do
	vim.g["loaded_" .. host .. "_provider"] = 0
end

local pack = vim.env.NIXNVIM_PACK
vim.opt.packpath:prepend(pack)
vim.opt.runtimepath:prepend(pack)
vim.env.NIXNVIM_OPT = pack .. "/pack/nixforge/opt"

local config = vim.env.NIXNVIM_CONFIG
vim.opt.runtimepath:prepend(config)
vim.opt.runtimepath:append(config .. "/after")
dofile(config .. "/init.lua")
