local M = {}

local disabled_highlights = {
  rmd = true, -- Keep Vim syntax highlighting for R Markdown code chunks.
  yaml = true, -- Disable yaml highlighting because Helm sucks :<
}

local group = vim.api.nvim_create_augroup('native-treesitter', { clear = true })

local no_highlights = { query = function() end }

local function check_highlight_query(lang)
  local ok, err = pcall(vim.treesitter.query.get, lang, 'highlights')
  if not ok then
    vim.schedule(function()
      vim.notify_once(('Tree-sitter highlights failed for %s. Run :TSUpdate and restart Neovim.\n%s'):format(lang, err), vim.log.levels.WARN)
    end)
  end
  return ok
end

local function guard_injected_highlights(highlighter)
  local get_query = highlighter.get_query
  local queries = {}

  -- Neovim can discover injected languages during redraw. Its get_query()
  -- destroys the buffer's highlighter if compiling any language's query fails.
  function highlighter:get_query(lang)
    if not queries[lang] then
      queries[lang] = check_highlight_query(lang) and get_query(self, lang) or no_highlights
    end
    return queries[lang]
  end
end

local native_start = vim.treesitter.start

local function start_checked(bufnr, parser)
  -- Check the query before the highlighter changes the buffer's syntax state.
  if not check_highlight_query(parser:lang()) then
    vim.treesitter.stop(bufnr)
    if vim.g.syntax_on == 1 and vim.bo[bufnr].syntax == '' then
      vim.bo[bufnr].syntax = vim.bo[bufnr].filetype
    end
    return
  end

  local highlighters = vim.treesitter.highlighter
  local highlighter = highlighters.active[bufnr]
  if not highlighter or highlighter.tree ~= parser then
    native_start(bufnr, parser:lang())
    highlighter = highlighters.active[bufnr]
  end
  if highlighter.get_query == highlighters.get_query then
    guard_injected_highlights(highlighter)
  end
end

-- Built-in ftplugins call start() during FileType, before our autocmd runs.
function vim.treesitter.start(bufnr, lang)
  if not bufnr or bufnr == 0 then
    bufnr = vim.api.nvim_get_current_buf()
  end
  -- Match native start()'s loading behavior, including the swapfile prompt.
  if not vim.api.nvim_buf_is_loaded(bufnr) then
    if vim.api.nvim_buf_get_name(bufnr) ~= '' then
      pcall(vim.api.nvim_buf_call, bufnr, vim.cmd.edit)
    else
      vim.fn.bufload(bufnr)
    end
  end
  start_checked(bufnr, assert(vim.treesitter.get_parser(bufnr, lang)))
end

local function maybe_start(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  if vim.bo[bufnr].buftype ~= '' or vim.b[bufnr].bigfile_disable_treesitter or disabled_highlights[vim.bo[bufnr].filetype] then
    pcall(vim.treesitter.stop, bufnr)
    return
  end

  local parser = vim.treesitter.get_parser(bufnr)
  if parser then
    start_checked(bufnr, parser)
  end
end

function M.setup()
  vim.api.nvim_create_autocmd({ 'FileType', 'BufEnter' }, {
    group = group,
    callback = function(args)
      maybe_start(args.buf)
    end,
  })

  vim.api.nvim_create_autocmd('OptionSet', {
    group = group,
    pattern = 'filetype',
    callback = function()
      maybe_start(vim.api.nvim_get_current_buf())
    end,
  })

  maybe_start(vim.api.nvim_get_current_buf())
end

M.setup()

return M
