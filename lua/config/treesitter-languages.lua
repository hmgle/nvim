local M = {}

M.min_cli_version = '0.26.1'

local function cli_available()
  if vim.fn.executable 'tree-sitter' ~= 1 then
    return false
  end

  local ok, result = pcall(function()
    return vim.system({ 'tree-sitter', '--version' }, { text = true }):wait(1000)
  end)
  local version = ok and result.code == 0 and vim.version.parse(result.stdout)
  return version and vim.version.ge(version, M.min_cli_version)
end

M.has_cli = cli_available()

M.parsers = {
  'c',
  'erlang',
  'go',
  'html',
  'javascript',
  'lua',
  'markdown',
  'markdown_inline',
  'python',
  'ruby',
  'rust',
  'typescript',
  'yaml',
  'zig',
}

M.rainbow = {
  'c',
  'erlang',
  'go',
  'javascript',
  'lua',
  'markdown',
  'python',
  'ruby',
  'rust',
  'zig',
}

local install_task

function M.install()
  if not install_task then
    install_task = require('nvim-treesitter').install(M.parsers)
  end
  return install_task
end

return M
