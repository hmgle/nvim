-- nvim --headless -u NONE -i NONE -l tests/treesitter-sync.lua
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(arg[0])))
vim.opt.rtp:prepend(root)
vim.opt.rtp:append(vim.fn.stdpath 'data' .. '/lazy/nvim-treesitter')
local scratch = vim.fn.tempname()
local assets = scratch .. '/assets'
local grammar = scratch .. '/grammar'
vim.fn.mkdir(grammar, 'p')
vim.fn.writefile({ [[module.exports = grammar({ name: 'fixture', rules: { source_file: $ => 'test' } })]] }, grammar .. '/grammar.js')
local gen = vim.system({ 'tree-sitter', 'generate', '--abi', '14' }, { cwd = grammar }):wait()
assert(gen.code == 0, gen.stderr)
require('nvim-treesitter').setup { install_dir = assets }
local languages = require 'config.treesitter-languages'
languages.parsers = { 'go' }
-- Use local parser builds and the plugin's own Go and C# query directories.
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  callback = function()
    for _, lang in ipairs { 'go', 'c_sharp' } do
      require('nvim-treesitter.parsers')[lang].install_info = { path = grammar, revision = 'fixture' }
    end
  end,
})

local function sync()
  dofile(root .. '/scripts/sync-treesitter.lua')
end

-- An extra installed language fails to link its queries after recording the revision.
local target = assets .. '/queries/c_sharp'
vim.fn.mkdir(target, 'p')
assert(not pcall(sync), 'obstructed update must fail')
assert(vim.fn.readfile(assets .. '/parser-info/c_sharp.revision')[1] == 'fixture')
assert(not pcall(sync), 'unrepaired queries must still fail on retry')
assert(vim.uv.fs_rmdir(target))
sync()
assert(vim.fn.filereadable(target .. '/highlights.scm') == 1)

local parser = assets .. '/parser/go.so'
assert(vim.uv.fs_unlink(parser))
sync()
assert(vim.fn.filereadable(parser) == 1)

local revision = assets .. '/parser-info/go.revision'
assert(vim.uv.fs_unlink(revision))
sync()
assert(vim.fn.readfile(revision)[1] == 'fixture')

vim.fn.delete(scratch, 'rf')
print 'Tree-sitter sync regression checks passed'
