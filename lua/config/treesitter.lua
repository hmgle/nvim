local M = {}

local disabled_highlights = {
  rmd = true, -- Keep Vim syntax highlighting for R Markdown code chunks.
  yaml = true, -- Disable yaml highlighting because Helm sucks :<
}

local group = vim.api.nvim_create_augroup('native-treesitter', { clear = true })

local function maybe_start(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  if vim.bo[bufnr].buftype ~= '' or vim.b[bufnr].bigfile_disable_treesitter or disabled_highlights[vim.bo[bufnr].filetype] then
    pcall(vim.treesitter.stop, bufnr)
    return
  end

  local parser = vim.treesitter.get_parser(bufnr)
  if not parser then
    return
  end

  -- Check the query before the highlighter changes the buffer's syntax state.
  local lang = parser:lang()
  local ok, err = pcall(vim.treesitter.query.get, lang, 'highlights')
  if not ok then
    vim.treesitter.stop(bufnr)
    if vim.g.syntax_on == 1 and vim.bo[bufnr].syntax == '' then
      vim.bo[bufnr].syntax = vim.bo[bufnr].filetype
    end
    vim.notify_once(('Tree-sitter highlights failed for %s. Run :TSUpdate and restart Neovim.\n%s'):format(lang, err), vim.log.levels.WARN)
    return
  end

  vim.treesitter.start(bufnr)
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
