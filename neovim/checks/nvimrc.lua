assert(vim.fn.exepath('stylua') == vim.env.HOME .. '/bin/stylua', 'project formatter lost precedence')
assert(vim.fn.executable('nil') == 1, 'missing bundled Nix LSP')
assert(not package.loaded.oil, 'Oil loaded at startup')

for lang, source in pairs({ nix = '{ foo = 1; }', http = 'GET https://example.org\n' }) do
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(source, '\n'))
  local parser = vim.treesitter.get_parser(0, lang)
  assert(not parser:parse()[1]:root():has_error(), 'invalid parse for ' .. lang)
  assert(vim.treesitter.query.get(lang, 'highlights'), 'missing highlights for ' .. lang)
end

vim.cmd('setfiletype http')
assert(vim.fn.exists(':Rest') == 2, 'HTTP filetype did not load rest.nvim')
require('mimetypes')
require('xml2lua')

require('telescope')
assert(package.loaded.fzf_lib, 'native FZF extension failed to load')

vim.cmd('enew!')
vim.cmd('Oil')
vim.cmd('help oil.nvim')
assert(vim.fn.expand('%:t') == 'oil.txt', 'missing Oil help')
