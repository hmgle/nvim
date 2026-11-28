-- nvim --headless -u NONE -i NONE -l tests/treesitter-highlights.lua
-- nvim --headless -u ./init.lua -i NONE -l tests/treesitter-highlights.lua
local config = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(arg[0])))
vim.opt.runtimepath:prepend(config)
vim.cmd 'filetype plugin on'
vim.cmd 'syntax on'

local warnings = {}
vim.notify = function(message, level)
  assert(level == vim.log.levels.WARN, message)
  warnings[#warnings + 1] = message
end

vim.treesitter.query.set('lua', 'highlights', '(invalid_lua_node) @error')
require 'config.treesitter'

local buf = vim.api.nvim_get_current_buf()
vim.bo[buf].filetype = 'markdown'
vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
  '# Title',
  '',
  '```lua',
  'local value = 1',
  '```',
  '',
  '```vim',
  'let value = 1',
  '```',
})
local parser = assert(vim.treesitter.get_parser(buf))
parser:parse(true)
assert(parser:children().lua and parser:children().vim, 'both fenced languages must be injected')

local function has_capture(row, lang)
  return vim.iter(vim.treesitter.get_captures_at_pos(buf, row, 0)):any(function(capture)
    return capture.lang == lang
  end)
end

assert(not has_capture(3, 'lua'), 'bad injected query must be skipped')
assert(has_capture(0, 'markdown'), 'Markdown must stay highlighted')
assert(has_capture(7, 'vim'), 'valid injections must stay highlighted')
assert(vim.b[buf].ts_highlight, 'the Markdown highlighter must stay active')

local path = vim.fn.tempname() .. '.lua'
vim.fn.writefile({ 'local value = 1' }, path)
vim.cmd.edit { path, bang = true }
assert(vim.bo.filetype == 'lua')
assert(vim.bo.omnifunc == 'v:lua.vim.lua_omnifunc', 'the built-in Lua ftplugin must finish loading')
assert(not vim.b.ts_highlight, 'the same query must fall back for a Lua buffer')
assert(vim.bo.syntax == 'lua', 'Lua must use Vim syntax highlighting')

local function unloaded_file(suffix, line)
  local filename = vim.fn.tempname() .. suffix
  vim.fn.writefile({ line }, filename)
  local bufnr = vim.fn.bufadd(filename)
  assert(not vim.api.nvim_buf_is_loaded(bufnr))
  return bufnr
end

local unloaded = unloaded_file('.lua', 'local value = 2')
vim.treesitter.start(unloaded)
assert(vim.api.nvim_buf_is_loaded(unloaded))
assert(not vim.b[unloaded].ts_highlight and vim.bo[unloaded].syntax == 'lua', 'unloaded Lua buffer must fall back')

local explicit = unloaded_file('.txt', 'let value = 2')
vim.treesitter.start(explicit, 'vim')
assert(vim.treesitter.highlighter.active[explicit].tree:lang() == 'vim', 'start must honor an explicit language after loading')

local settled = false
vim.schedule(function()
  settled = true
end)
assert(vim.wait(1000, function()
  return settled
end))
assert(#warnings == 1 and warnings[1]:find('invalid_lua_node', 1, true), vim.inspect(warnings))
print 'Tree-sitter highlight regression checks passed'
