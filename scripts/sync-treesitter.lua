local languages = require 'config.treesitter-languages'

assert(languages.has_cli, ('Install tree-sitter-cli >= %s on PATH.'):format(languages.min_cli_version))

local ts = require 'nvim-treesitter'
local config = require 'nvim-treesitter.config'
local timeout_ms = 300000
local installed = languages.install():wait(timeout_ms)
local expected = config.norm_languages(vim.list_extend(ts.get_installed(), languages.parsers), { unsupported = true })
assert(installed, 'Tree-sitter parser installation failed. See the installation messages above.')

local parsers = require 'nvim-treesitter.parsers'
local parser_dir = config.get_install_dir 'parser'
local revision_dir = config.get_install_dir 'parser-info'
local query_dir = config.get_install_dir 'queries'
local bundled = require('nvim-treesitter.install').get_package_path('runtime', 'queries')

local function invalid_asset(lang)
  local repo = parsers[lang].install_info
  local parser = vim.fs.joinpath(parser_dir, lang .. '.so')
  if repo and vim.fn.filereadable(parser) == 0 then
    return parser
  end

  local revision = vim.fs.joinpath(revision_dir, lang .. '.revision')
  if repo and repo.revision and vim.fn.filereadable(revision) == 0 then
    return revision
  end

  local target = vim.fs.joinpath(query_dir, lang)
  local source = vim.fs.joinpath(bundled, lang)
  if repo and repo.queries then
    if not repo.path then
      -- Downloaded query sources are removed after installation.
      if #vim.fn.globpath(target, '*.scm', false, true) == 0 then
        return target
      end
      return
    end
    source = vim.fs.joinpath(vim.fs.normalize(repo.path), repo.queries)
  elseif vim.fn.isdirectory(source) == 0 then
    return -- This language has no bundled queries.
  end

  local expected_source = vim.uv.fs_realpath(source)
  if not expected_source or vim.uv.fs_realpath(target) ~= expected_source then
    return target
  end
  for name in vim.fs.dir(source) do
    local query = vim.fs.joinpath(target, name)
    if vim.endswith(name, '.scm') and vim.fn.filereadable(query) == 0 then
      return query
    end
  end
end

local incomplete = vim.tbl_filter(invalid_asset, expected)
if #incomplete > 0 then
  local repaired = ts.install(incomplete, { force = true, summary = true }):wait(timeout_ms)
  assert(repaired, 'Tree-sitter repair failed. See the installation messages above.')
end

local updated = ts.update(nil, { summary = true }):wait(timeout_ms)
assert(updated, 'Tree-sitter parser update failed. See the update messages above.')
for _, lang in ipairs(expected) do
  local invalid = invalid_asset(lang)
  if invalid then
    error('Invalid Tree-sitter asset after synchronization: ' .. invalid)
  end
end
