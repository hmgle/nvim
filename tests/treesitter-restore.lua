-- nvim --headless -u NONE -i NONE -l tests/treesitter-restore.lua [commit]
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(arg[0])))
local plugins = vim.fn.stdpath 'data' .. '/lazy'
local origin = plugins .. '/nvim-treesitter'
local scratch = vim.fn.tempname()
local checkout = scratch .. '/lazy/nvim-treesitter'
vim.env.XDG_DATA_HOME = scratch .. '/data'
vim.env.XDG_STATE_HOME = scratch .. '/state'
vim.env.XDG_CACHE_HOME = scratch .. '/cache'
local assets = vim.fn.stdpath 'data' .. '/treesitter'
local grammar = scratch .. '/grammar'

local function command(args, cwd)
  local result = vim.system(args, { cwd = cwd, text = true }):wait()
  assert(result.code == 0, result.stderr)
  return vim.trim(result.stdout)
end

local locked = command({ 'git', 'rev-parse', arg[1] or 'HEAD' }, origin)
command { 'git', 'clone', '-q', '--shared', origin, checkout }
command({ 'git', 'checkout', '-q', locked }, checkout)
local lockfile = scratch .. '/lazy-lock.json'
vim.fn.writefile({ vim.json.encode { ['nvim-treesitter'] = { branch = 'main', commit = locked } } }, lockfile)

-- Restore a plain ecma directory from the destination revision.
local ecma = assets .. '/queries/ecma'
vim.fn.mkdir(ecma, 'p')
local source = checkout .. '/runtime/queries/ecma'
for name in vim.fs.dir(source) do
  assert(vim.uv.fs_copyfile(source .. '/' .. name, ecma .. '/' .. name))
end
local inode = assert(vim.uv.fs_lstat(ecma)).ino
-- Give Lazy a different checkout without requiring historical blobs from
-- the user's (possibly partial) plugin clone.
vim.fn.writefile({ '; fixture from the previous checkout' }, source .. '/highlights.scm', 'a')
command({
  'git',
  '-c',
  'user.name=Fixture',
  '-c',
  'user.email=fixture@example.invalid',
  '-c',
  'core.hooksPath=/dev/null',
  'commit',
  '--no-gpg-sign',
  '-qam',
  'Change fixture queries',
}, checkout)

vim.fn.mkdir(grammar)
vim.fn.writefile({ [[module.exports = grammar({ name: 'fixture', rules: { source_file: $ => 'test' } })]] }, grammar .. '/grammar.js')
command({ 'tree-sitter', 'generate', '--abi', '14' }, grammar)
vim.opt.rtp:prepend(root)
vim.opt.rtp:prepend(plugins .. '/lazy.nvim')
local languages = require 'config.treesitter-languages'
languages.parsers = { 'javascript' }
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  callback = function()
    require('nvim-treesitter.parsers').javascript.install_info = { path = grammar, revision = command({ 'git', 'rev-parse', 'HEAD' }, checkout) }
  end,
})

local spec = assert(vim.iter(require 'plugins'):find(function(entry)
  return type(entry) == 'table' and entry[1] == 'nvim-treesitter/nvim-treesitter'
end))
spec.url = origin
vim.go.loadplugins = true
require('lazy').setup({ spec }, {
  root = scratch .. '/lazy',
  lockfile = lockfile,
  pkg = { enabled = false },
  readme = { enabled = false },
  performance = { rtp = { reset = false } },
})

vim.cmd 'Lazy! restore nvim-treesitter'
assert(command({ 'git', 'rev-parse', 'HEAD' }, checkout) == locked)
local function build_task()
  return assert(
    vim.iter(require('lazy.core.config').plugins['nvim-treesitter']._.tasks):find(function(task)
      return task.name == 'build'
    end),
    'Lazy must run the build hook'
  )
end
local task = build_task()
assert(not task:has_errors(), task:output())
assert(vim.fn.readblob(assets .. '/parser-info/javascript.revision') == locked, 'restore must wait for the new revision')
assert(vim.uv.fs_lstat(ecma).type == 'directory' and vim.uv.fs_lstat(ecma).ino == inode)
dofile(root .. '/scripts/sync-treesitter.lua')

-- An incompatible copy must fail the build, and a later build must recover.
vim.fn.writefile({ '(obsolete_node) @error' }, ecma .. '/extra.scm')
vim.cmd 'Lazy! build nvim-treesitter'
task = build_task()
assert(task:has_errors() and task:output():find('extra.scm', 1, true), 'Lazy must report the offending query')
assert(vim.uv.fs_unlink(ecma .. '/extra.scm'))
assert(vim.uv.fs_unlink(assets .. '/parser/javascript.so'))
vim.cmd 'Lazy! build nvim-treesitter'
task = build_task()
assert(not task:has_errors(), task:output())
assert(vim.fn.filereadable(assets .. '/parser/javascript.so') == 1)
vim.fn.delete(scratch, 'rf')
print 'Tree-sitter Lazy restore regression checks passed'
