local function verify_copy(source, target)
  local expected = {}
  for name in vim.fs.dir(source) do
    if vim.endswith(name, '.scm') then
      expected[name] = true
      local copy = vim.fs.joinpath(target, name)
      if vim.fn.filereadable(copy) == 0 or vim.fn.readblob(copy) ~= vim.fn.readblob(vim.fs.joinpath(source, name)) then
        error(('Query copy differs at %s. Move %s aside and rerun sync.'):format(copy, target))
      end
    end
  end
  for name in vim.fs.dir(target) do
    if vim.endswith(name, '.scm') and not expected[name] then
      error(('Unexpected query %s in %s. Move it aside and rerun sync.'):format(name, target))
    end
  end
end

return function(wait)
  local languages = require 'config.treesitter-languages'

  assert(languages.has_cli, ('Install tree-sitter-cli >= %s on PATH.'):format(languages.min_cli_version))

  local ts = require 'nvim-treesitter'
  local config = require 'nvim-treesitter.config'
  -- Startup may still be installing from the checkout that Lazy just replaced.
  -- Let it finish writing, then let install() reload the current registry.
  if languages.startup_install then
    local startup = languages.startup_install
    languages.startup_install = nil
    wait(startup)
  end
  local installed = wait(ts.install(languages.parsers))
  assert(installed, 'Tree-sitter parser installation failed. See the installation messages above.')
  local expected = config.norm_languages(vim.list_extend(ts.get_installed(), languages.parsers), { unsupported = true })

  local parsers = require 'nvim-treesitter.parsers'
  local parser_dir = config.get_install_dir 'parser'
  local revision_dir = config.get_install_dir 'parser-info'
  local query_dir = config.get_install_dir 'queries'
  local bundled = require('nvim-treesitter.install').get_package_path('runtime', 'queries')
  local verified_copies = {}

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
    local stat = vim.uv.fs_lstat(target)
    if not expected_source or not stat then
      return target
    elseif stat.type == 'directory' then
      verify_copy(source, target)
      verified_copies[lang] = true
      return
    elseif vim.uv.fs_realpath(target) ~= expected_source then
      return target
    end
    for name in vim.fs.dir(source) do
      local query = vim.fs.joinpath(target, name)
      if vim.endswith(name, '.scm') and vim.fn.filereadable(query) == 0 then
        return query
      end
    end
  end

  local function run_task(action, targets, options)
    if not next(verified_copies) then
      return wait(action(targets, options))
    end

    -- Both operations reload the registry, fire User TSUpdate, then expand
    -- requires. Keep verified copies out of that expansion. Explicit targets
    -- still run, including any parser that needs its own revision updated.
    local saved = {}
    local hook = vim.api.nvim_create_autocmd('User', {
      pattern = 'TSUpdate',
      callback = function()
        for _, spec in pairs(require 'nvim-treesitter.parsers') do
          if spec.requires then
            local remaining = vim.tbl_filter(function(lang)
              return not verified_copies[lang]
            end, spec.requires)
            if #remaining < #spec.requires then
              saved[spec] = spec.requires
              spec.requires = remaining
            end
          end
        end
      end,
    })
    -- The locked installer expands requires before its first asynchronous job.
    -- Restore the registry before yielding to Lazy or the headless event loop.
    local ok, task = pcall(action, targets, options)
    vim.api.nvim_del_autocmd(hook)
    for spec, requires in pairs(saved) do
      spec.requires = requires
    end
    if not ok then
      error(task)
    end
    return wait(task)
  end

  local incomplete = vim.tbl_filter(invalid_asset, expected)
  if #incomplete > 0 then
    local repaired = run_task(ts.install, incomplete, { force = true, summary = true })
    assert(repaired, 'Tree-sitter repair failed. See the installation messages above.')
  end

  -- Updating "all" would relink even verified directory copies of query-only
  -- languages. Ask the updater for parser revisions that still need its work.
  local updates = vim.tbl_filter(function(lang)
    local repo = parsers[lang].install_info
    return repo and (not repo.revision or vim.fn.readblob(vim.fs.joinpath(revision_dir, lang .. '.revision')) ~= repo.revision)
  end, expected)
  if #updates > 0 then
    local updated = run_task(ts.update, updates, { summary = true })
    assert(updated, 'Tree-sitter parser update failed. See the update messages above.')
  end

  for _, lang in ipairs(expected) do
    local invalid = invalid_asset(lang)
    if invalid then
      error('Invalid Tree-sitter asset after synchronization: ' .. invalid)
    end
  end
end
