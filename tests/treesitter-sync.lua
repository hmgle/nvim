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
-- Use local parser builds and the plugin's own queries and dependencies.
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  callback = function()
    for _, lang in ipairs { 'go', 'c_sharp', 'javascript' } do
      require('nvim-treesitter.parsers')[lang].install_info = { path = grammar, revision = 'fixture' }
    end
  end,
})

local function sync()
  dofile(root .. '/scripts/sync-treesitter.lua')
end

local function copy_queries(source, dest)
  vim.fn.mkdir(dest)
  for name in vim.fs.dir(source) do
    if vim.endswith(name, '.scm') then
      assert(vim.uv.fs_copyfile(source .. '/' .. name, dest .. '/' .. name))
    end
  end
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

-- A previous checkout can supply every expected filename at the wrong revision.
local current = assert(vim.uv.fs_realpath(target))
local stale = scratch .. '/old-queries'
copy_queries(current, stale)
vim.fn.writefile({ '(obsolete_node) @error' }, stale .. '/highlights.scm')
assert(vim.uv.fs_unlink(target))
assert(vim.uv.fs_symlink(stale, target, { dir = true }))
sync()
assert(vim.uv.fs_realpath(target) == current, 'sync must relink queries to the current checkout')

local parser = assets .. '/parser/go.so'
assert(vim.uv.fs_unlink(parser))
sync()
assert(vim.fn.filereadable(parser) == 1)

local revision = assets .. '/parser-info/go.revision'
assert(vim.uv.fs_unlink(revision))
sync()
assert(vim.fn.readfile(revision)[1] == 'fixture')
vim.fn.writefile({ 'previous' }, revision, 'b')
sync()
assert(vim.fn.readblob(revision) == 'fixture', 'outdated parser revisions must still be updated')

-- A backup may have materialized links, including query-only dependencies.
local go = assets .. '/queries/go'
local source = assert(vim.uv.fs_realpath(go))
assert(vim.uv.fs_unlink(go))
copy_queries(source, go)
copy_queries(vim.fs.joinpath(vim.fs.dirname(source), 'ecma'), assets .. '/queries/ecma')
local before = assert(vim.uv.fs_stat(parser))
sync()
assert(vim.uv.fs_lstat(go).type == 'directory')
assert(vim.deep_equal(before.mtime, vim.uv.fs_stat(parser).mtime), 'matching copies must not rebuild the parser')

local highlights = go .. '/highlights.scm'
vim.fn.writefile({ '(obsolete_node) @error' }, highlights)
assert(not pcall(sync), 'changed query must fail verification')
assert(vim.uv.fs_unlink(highlights))
assert(not pcall(sync), 'missing query must fail verification')
assert(vim.uv.fs_copyfile(source .. '/highlights.scm', highlights))
vim.fn.writefile({ '(obsolete_node) @error' }, go .. '/removed.scm')
assert(not pcall(sync), 'obsolete query must fail verification')
assert(vim.uv.fs_unlink(go .. '/removed.scm'))
sync()

-- Both update() and forced install() expand JavaScript's query dependencies.
assert(require('nvim-treesitter').install('javascript'):wait(30000))
local ecma = assets .. '/queries/ecma'
local ecma_inode = assert(vim.uv.fs_lstat(ecma)).ino
local js_revision = assets .. '/parser-info/javascript.revision'
local js_parser = assets .. '/parser/javascript.so'
vim.fn.writefile({ 'previous' }, js_revision, 'b')
sync()
assert(vim.fn.readblob(js_revision) == 'fixture', 'the first sync must update JavaScript')
assert(vim.uv.fs_unlink(js_parser))
assert(vim.uv.fs_unlink(assets .. '/queries/jsx'))
sync()
assert(vim.fn.filereadable(js_parser) == 1, 'the first sync must repair JavaScript')
assert(vim.fn.filereadable(assets .. '/queries/jsx/highlights.scm') == 1, 'missing dependencies must still be repaired')
assert(vim.uv.fs_lstat(ecma).type == 'directory' and vim.uv.fs_lstat(ecma).ino == ecma_inode, 'sync must preserve the verified ecma directory')
assert(vim.list_contains(require('nvim-treesitter.parsers').javascript.requires, 'ecma'), 'sync must restore the parser registry')

vim.fn.delete(scratch, 'rf')
print 'Tree-sitter sync regression checks passed'
