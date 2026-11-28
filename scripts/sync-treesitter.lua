local languages = require 'config.treesitter-languages'

assert(languages.has_cli, ('Install tree-sitter-cli >= %s on PATH.'):format(languages.min_cli_version))

local timeout_ms = 300000
local installed = languages.install():wait(timeout_ms)
local updated = require('nvim-treesitter').update(nil, { summary = true }):wait(timeout_ms)
assert(installed and updated, 'Tree-sitter parser synchronization failed. See the installation and update messages above.')
