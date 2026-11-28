local treesitter_languages = require 'config.treesitter-languages'
local min_treesitter_cli = '0.26.1'

local function treesitter_cli_available()
  if vim.fn.executable 'tree-sitter' ~= 1 then
    return false
  end

  local ok, result = pcall(function()
    return vim.system({ 'tree-sitter', '--version' }, { text = true }):wait(1000)
  end)
  local version = ok and result.code == 0 and vim.version.parse(result.stdout)
  return version and vim.version.ge(version, min_treesitter_cli)
end

local has_treesitter_cli = treesitter_cli_available()
local render_markdown_filetypes = { 'markdown', 'rmd', 'Avante' }

local function is_bigfile(bufnr)
  return vim.b[bufnr].bigfile_detected == 1
end

return {
  'nvim-lua/plenary.nvim',

  {
    'godlygeek/tabular',
    cmd = { 'Tabularize', 'GTabularize', 'AddTabularPattern', 'AddTabularPipeline' },
  },
  {
    'NMAC427/guess-indent.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      require 'config.guess-indent'
    end,
  },
  {
    'tpope/vim-fugitive',
    cmd = {
      'G',
      'Git',
      'Gcd',
      'Glcd',
      'Gclog',
      'GcLog',
      'Gllog',
      'GlLog',
      'Gdiffsplit',
      'Ghdiffsplit',
      'Gvdiffsplit',
      'Ge',
      'Gedit',
      'Gpedit',
      'Gsplit',
      'Gvsplit',
      'Gtabedit',
      'Gdrop',
      'Gr',
      'Gw',
      'Gwq',
      'Gwrite',
      'Gread',
      'Ggrep',
      'Glgrep',
      'GMove',
      'GRename',
      'GDelete',
      'GRemove',
      'GUnlink',
      'GBrowse',
    },
  },
  {
    'kylechui/nvim-surround',
    keys = {
      { '<C-g>s', mode = 'i' },
      { '<C-g>S', mode = 'i' },
      { 'ys', mode = 'n' },
      { 'yS', mode = 'n' },
      { 'ds', mode = 'n' },
      { 'cs', mode = 'n' },
      { 'S', mode = 'x' },
      { 'gS', mode = 'x' },
    },
    config = function()
      require('nvim-surround').setup {
        -- Configuration here, or leave empty to use defaults
      }
    end,
  },
  {
    'tpope/vim-abolish',
    cmd = { 'Abolish', 'Subvert' },
    event = 'VeryLazy',
  },
  'tpope/vim-repeat',

  {
    'nvim-tree/nvim-tree.lua',
    version = '*',
    cmd = { 'NvimTreeToggle', 'NvimTreeFocus', 'NvimTreeFindFile' },
    keys = {
      { '<leader>tt', '<cmd>NvimTreeToggle<cr>', desc = 'Toggle explorer' },
      { '<leader>tf', '<cmd>NvimTreeFindFile<cr>', desc = 'Reveal file in explorer' },
    },
    dependencies = {
      'nvim-tree/nvim-web-devicons',
    },
    config = function()
      require 'config.nvim-tree'
    end,
  },

  {
    'hedyhli/outline.nvim',
    lazy = true,
    cmd = { 'Outline', 'OutlineOpen' },
    keys = { -- mapping to toggle outline
      { '<c-w><c-e>', '<cmd>Outline!<CR>', desc = 'Toggle outline' },
    },
    opts = {
      symbol_folding = {
        autofold_depth = false,
      },
    },
  },

  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {
      jump = {
        autojump = true,
        nohlsearch = true,
      },
      label = {
        uppercase = false,
      },
      highlight = {
        -- show a backdrop with hl FlashBackdrop
        backdrop = false,
        -- Highlight the search matches
        matches = false,
        groups = {
          label = 'FlashMatch',
        },
      },
      modes = {
        char = {
          jump_labels = false,
          multi_line = false,
          highlight = {
            backdrop = false,
            matches = false,
            groups = {
              label = 'FlashMatch',
            },
          },
        },
      },
    },
    keys = {
      {
        's',
        mode = { 'n', 'x', 'o' },
        function()
          require('flash').jump()
        end,
        desc = 'Flash',
      },
      {
        'S',
        mode = { 'n', 'o' },
        function()
          require('flash').treesitter()
        end,
        desc = 'Flash Treesitter',
      },
      {
        'r',
        mode = 'o',
        function()
          require('flash').remote()
        end,
        desc = 'Remote Flash',
      },
      {
        'R',
        mode = { 'o', 'x' },
        function()
          require('flash').treesitter_search()
        end,
        desc = 'Treesitter Search',
      },
    },
  },

  {
    'aaronik/treewalker.nvim',
    opts = {
      highlight = true, -- default is false
    },
    keys = {
      {
        '<c-d>',
        mode = { 'n', 'v' },
        function()
          require('treewalker').move_down()
        end,
        desc = 'Treewalker move_down',
      },
      {
        '<c-u>',
        mode = { 'n', 'v' },
        function()
          require('treewalker').move_up()
        end,
        desc = 'Treewalker move_down',
      },
      {
        '<leader>h',
        mode = { 'n', 'v' },
        function()
          require('treewalker').move_out()
        end,
        desc = 'Treewalker move_out',
      },
      {
        '<leader>l',
        mode = { 'n', 'v' },
        function()
          require('treewalker').move_in()
        end,
        desc = 'Treewalker move_in',
      },
    },
  },

  {
    'kevinhwang91/nvim-hlslens',
    config = function()
      require('hlslens').setup()
      local kopts = { noremap = true, silent = true }

      vim.api.nvim_set_keymap('n', 'n', [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR><Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', 'N', [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR><Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', '*', [[*<Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', '#', [[#<Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', 'g*', [[g*<Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', 'g#', [[g#<Cmd>lua require('hlslens').start()<CR>]], kopts)
    end,
  },

  {
    'ianva/vim-youdao-translater',
    cmd = { 'Ydc', 'Ydv', 'Yde' },
    keys = {
      { '<leader>ee', '<cmd>Ydv<cr>', mode = 'x', desc = 'Translate selection' },
      { '<leader>ee', '<cmd>Ydc<cr>', mode = 'n', desc = 'Translate word' },
      { '<leader>yd', '<cmd>Yde<cr>', mode = 'n', desc = 'Open translator' },
    },
  },
  {
    'Yggdroot/LeaderF',
    enabled = false,
    init = function()
      vim.g.Lf_ShortcutF = '<leader>fp'
      vim.g.Lf_UseCache = 0
      vim.g.Lf_PreviewInPopup = 0
      vim.g.Lf_HideHelp = 1
      vim.g.Lf_CommandMap = {
        ['<ESC>'] = { '<ESC>', '<C-O>' },
      }
    end,
    build = ':LeaderfInstallCExtension',
  },
  {
    'ojroques/nvim-hardline',
    config = function()
      local utils = require 'utils'

      local function set_hardline_statusline(active)
        local statusline = active and [[%{%luaeval('require("hardline").update_statusline(true)')%}]]
          or [[%{%luaeval('require("hardline").update_statusline(false)')%}]]
        utils.set_local_window_option(0, 'statusline', statusline, { float_value = '' })
      end

      require('hardline').setup {
        bufferline = true,
        bufferline_settings = {
          show_index = true,
        },
        theme = 'nordic',
      }

      local group = vim.api.nvim_create_augroup('hardline', { clear = true })
      vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter' }, {
        group = group,
        callback = function()
          set_hardline_statusline(true)
        end,
      })
      vim.api.nvim_create_autocmd({ 'WinLeave', 'BufLeave' }, {
        group = group,
        callback = function()
          set_hardline_statusline(false)
        end,
      })
    end,
  },
  {
    'johann2357/nvim-smartbufs',
    keys = (function()
      local keys = {}
      for i = 1, 9 do
        table.insert(keys, {
          '<A-' .. i .. '>',
          '<Cmd>lua require("nvim-smartbufs").goto_buffer(' .. i .. ')<CR>',
          desc = 'Go to buffer ' .. i,
          mode = 'n',
        })
      end
      return keys
    end)(),
  },

  {
    'ray-x/go.nvim',
    ft = { 'go', 'gomod' },
    config = function()
      require('go').setup {
        lsp_codelens = false,
        textobjects = false,
        lsp_inlay_hints = {
          -- Use Neovim's built-in inlay hints in 0.12.
          enable = false,
          style = 'inlay',
        },
      }
    end,
    cond = function()
      if vim.fn.executable 'go' ~= 1 then
        return false
      end

      local file = vim.fn.expand '%:p'
      if file == '' then
        return true
      end

      -- too slow to load on startup for big files
      local max_file_size = 512 * 1024 -- 512 KiB
      local file_size = vim.fn.getfsize(file)
      return file_size < 0 or file_size < max_file_size
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = function(plugin)
      if not has_treesitter_cli then
        vim.notify(
          ('Skipped Tree-sitter parser updates. Install tree-sitter-cli >= %s on PATH, then run :TSUpdate.'):format(min_treesitter_cli),
          vim.log.levels.WARN
        )
        return
      end

      require('lazy').load { plugins = { plugin } }
      -- Keep Lazy's build task pending until nvim-treesitter finishes updating.
      local build = require('lazy.async').running()
      local update_error, updated
      require('nvim-treesitter').update(nil, { summary = true }):await(vim.schedule_wrap(function(err, result)
        update_error, updated = err, result
        build:resume()
      end))
      build:suspend()
      if update_error or not updated then
        error(update_error or 'Tree-sitter parser update failed. See :TSLog for details.')
      end
    end,
    config = function()
      local treesitter = require 'nvim-treesitter'

      treesitter.setup {
        install_dir = vim.fn.stdpath 'data' .. '/treesitter',
      }
      if has_treesitter_cli then
        treesitter_languages.install()
      end

      require 'config.treesitter'
      require('config.treesitter-textobjects').setup()
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    lazy = false,
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
  },

  {
    'andymass/vim-matchup',
    event = 'BufRead',
    config = function()
      -- disable virtual text at end of line
      vim.g.matchup_matchparen_end_sign = ''
      vim.g.matchup_treesitter_disable_virtual_text = true
      -- show popup when cursor is on closing bracket
      vim.cmd 'highlight OffscreenPopup guibg=#FF0000CC guifg=blue'
      vim.g.matchup_matchparen_offscreen = {
        method = 'popup',
        highlight = 'OffscreenPopup',
      }

      local group = vim.api.nvim_create_augroup('matchup_filetype', { clear = true })
      local function initialize(callback, bufnr)
        if not is_bigfile(bufnr) then
          vim.fn[callback]()
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        callback = function(args)
          initialize('matchup#loader#init_buffer', args.buf)
        end,
      })

      if vim.g.matchup_delim_start_plaintext ~= 0 then
        vim.api.nvim_create_autocmd({ 'BufWinEnter', 'CmdwinEnter' }, {
          group = group,
          callback = function(args)
            initialize('matchup#loader#bufwinenter', args.buf)
          end,
        })
      end
    end,
  },

  -- autocompletion
  { -- gh copilot
    'zbirenbaum/copilot.lua',
    cmd = 'Copilot',
    build = ':Copilot auth',
    config = function()
      vim.g.copilot_manual_enabled = vim.g.copilot_manual_enabled == true

      local copilot_command = require 'copilot.command'
      local enable = copilot_command._manual_orig_enable or copilot_command.enable
      local disable = copilot_command._manual_orig_disable or copilot_command.disable
      local default_should_attach = require('copilot.config.should_attach').default
      copilot_command._manual_orig_enable = enable
      copilot_command._manual_orig_disable = disable
      -- copilot.setup() implicitly calls command.enable(); swallow it until
      -- the user opts in. The `~= true` clause lets a config reload preserve
      -- a previously-enabled session.
      local block_setup_enable = true

      copilot_command.enable = function(...)
        if block_setup_enable and vim.g.copilot_manual_enabled ~= true then
          return
        end

        vim.g.copilot_manual_enabled = true
        return enable(...)
      end

      copilot_command.disable = function(...)
        vim.g.copilot_manual_enabled = false
        return disable(...)
      end

      require('copilot').setup {
        suggestion = { enabled = false },
        panel = { enabled = false },
        should_attach = function(bufnr, bufname)
          return vim.g.copilot_manual_enabled == true and default_should_attach(bufnr, bufname)
        end,
        filetypes = {
          markdown = true,
        },
        logger = {
          print_log = false,
        },
      }

      block_setup_enable = false
    end,
  },

  {
    'giuxtaposition/blink-cmp-copilot',
    lazy = true,
    dependencies = {
      { 'zbirenbaum/copilot.lua' },
    },
  },

  {
    'saghen/blink.cmp',
    dependencies = {
      'rafamadriz/friendly-snippets',
    },

    version = '*',
    event = 'InsertEnter',
    opts = {
      keymap = {
        preset = 'default',
        ['<C-k>'] = { 'select_prev', 'fallback' },
        ['<C-j>'] = { 'select_next', 'fallback' },
        ['<CR>'] = { 'accept', 'fallback' },
        ['<C-h>'] = {
          function()
            local snippets = require('blink.cmp.config').snippets
            local feedkeys = require('utils').feedkeys
            if snippets.active { direction = -1 } then
              vim.schedule(function()
                snippets.jump(-1)
              end)
            else
              feedkeys '<Left>'
            end
          end,
        },
        ['<C-l>'] = {
          function()
            local snippets = require('blink.cmp.config').snippets
            local feedkeys = require('utils').feedkeys
            if snippets.active { direction = 1 } then
              vim.schedule(function()
                snippets.jump(1)
              end)
            else
              feedkeys '<Right>'
            end
          end,
        },
      },

      appearance = {
        -- Sets the fallback highlight groups to nvim-cmp's highlight groups
        -- Useful for when your theme doesn't support blink.cmp
        -- will be removed in a future release
        use_nvim_cmp_as_default = false,
        -- Set to 'mono' for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = 'mono',

        kind_icons = {
          Copilot = '',
        },
      },

      sources = {
        providers = {
          copilot = {
            name = 'copilot',
            module = 'blink-cmp-copilot',
            enabled = function()
              return vim.g.copilot_manual_enabled == true
            end,
            -- score_offset = -5,
            async = true,
            transform_items = function(_, items)
              local CompletionItemKind = require('blink.cmp.types').CompletionItemKind
              local kind_idx = #CompletionItemKind + 1
              CompletionItemKind[kind_idx] = 'Copilot'
              for _, item in ipairs(items) do
                item.kind = kind_idx
              end
              return items
            end,
          },
        },
        default = function()
          local sources = { 'lsp', 'path', 'snippets', 'buffer' }
          if vim.g.copilot_manual_enabled == true then
            table.insert(sources, 'copilot')
          end
          return sources
        end,
      },

      cmdline = {
        enabled = true,
        completion = {
          menu = { auto_show = true },
          list = {
            selection = { preselect = false },
          },
        },
      },

      completion = {
        accept = {
          -- Experimental auto-brackets support
          auto_brackets = {
            -- Whether to auto-insert brackets for functions
            enabled = true,
          },
        },

        menu = {
          max_height = 36,
          draw = {
            columns = { { 'label', 'label_description', gap = 1 }, { 'kind' } },
            -- Use treesitter to highlight the label text
            -- treesitter = { 'lsp' },
          },
        },

        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
        -- Displays a preview of the selected item on the current line
        ghost_text = {
          enabled = true,
        },
      },
    },
    -- allows extending the providers array elsewhere in your config
    -- without having to redefine it
    opts_extend = {
      'sources.completion.enabled_providers',
      'sources.compat',
      'sources.default',
    },
  },

  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      require 'config.lspconf'
    end,

    dependencies = {
      {
        'williamboman/mason.nvim',
        opts = {
          ui = {
            icons = {
              package_installed = '✓',
              package_pending = '➜',
              package_uninstalled = '✗',
            },
          },
        },
      },
      { 'williamboman/mason-lspconfig.nvim' },
      {
        'ray-x/lsp_signature.nvim',
        event = 'InsertEnter',
      },
    },
  },

  {
    'stevearc/conform.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    keys = {
      {
        '<leader>gf',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        desc = 'Format buffer',
        silent = true,
      },
    },
    config = function()
      require 'config.conform'
    end,
  },

  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },
    -- Run save-time validation after Conform has formatted the buffer.
    dependencies = { 'stevearc/conform.nvim' },
    config = function()
      require 'config.lint'
    end,
  },

  {
    {
      'folke/lazydev.nvim',
      ft = 'lua', -- only load on lua files
      opts = {
        library = {
          { path = 'luvit-meta/library', words = { 'vim%.uv' } },
        },
      },
    },
    { 'Bilal2453/luvit-meta', lazy = true }, -- optional `vim.uv` typings
    { -- optional blink completion source for require statements and module annotations
      'saghen/blink.cmp',
      opts = {
        sources = {
          -- add lazydev to your completion providers
          default = function()
            local sources = { 'lsp', 'path', 'snippets', 'buffer', 'lazydev' }
            if vim.g.copilot_manual_enabled == true then
              table.insert(sources, 'copilot')
            end
            return sources
          end,
          providers = {
            -- dont show LuaLS require statements when lazydev has items
            lsp = { fallbacks = { 'lazydev' } },
            lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink' },
          },
        },
      },
    },
  },

  -- great ui for lsp
  {
    'glepnir/lspsaga.nvim',
    dependencies = 'nvim-lspconfig',
    config = function()
      require 'config.lspsaga'
    end,
    enabled = false,
  },

  {
    'nvim-telescope/telescope.nvim',
    dependencies = {
      'nvim-lua/popup.nvim',
      'rcarriga/nvim-notify',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release && cmake --install build --prefix build',
      },
      {
        'danielfalk/smart-open.nvim',
        branch = '0.2.x',
        enabled = vim.fn.has 'linux' ~= 1,
        config = function()
          require('telescope').setup {
            extensions = {
              smart_open = {
                cwd_only = true,
                filename_first = false,
              },
            },
          }
          -- require('telescope').load_extension 'smart_open'
        end,
        dependencies = {
          'kkharji/sqlite.lua',
          { 'nvim-telescope/telescope-fzy-native.nvim' },
        },
      },

      {
        'nvim-telescope/telescope-frecency.nvim',
        enabled = vim.fn.has 'linux' == 1,
        config = function()
          require('telescope').setup {
            extensions = {
              frecency = {
                -- https://github.com/nvim-telescope/telescope-frecency.nvim/issues/270
                db_safe_mode = false,
                matcher = 'fuzzy',
                show_scores = true,
                show_filter_column = false,
              },
            },
          }
          require('telescope').load_extension 'frecency'
        end,
      },

      'nvim-telescope/telescope-ui-select.nvim',
    },
    cmd = 'Telescope',
    keys = {
      {
        '<leader>ff',
        function()
          require('telescope.builtin').find_files()
        end,
        desc = 'Find files',
      },
      {
        '<leader>fg',
        function()
          require('telescope.builtin').live_grep()
        end,
        desc = 'Live grep',
      },
      '<leader>fb',
      {
        '<leader>fh',
        function()
          require('telescope.builtin').help_tags()
        end,
        desc = 'Help tags',
      },
    },
    config = function()
      require 'config.telescope'
    end,
    enabled = true,
  },

  {
    'AckslD/nvim-neoclip.lua',
    dependencies = {
      { 'nvim-telescope/telescope.nvim' },
    },
    config = function()
      require 'config.neoclip'
    end,
    enabled = false,
  },

  {
    'gbprod/yanky.nvim',
    dependencies = {
      { 'nvim-telescope/telescope.nvim' },
    },
    event = 'VeryLazy',
    config = function()
      require 'config.yanky'
    end,
  },

  {
    'gbprod/substitute.nvim',
    keys = {
      { '<leader>r', mode = { 'n', 'x' } },
      { '<leader>rs', mode = 'n' },
      { '<leader>rS', mode = 'n' },
    },
    config = function()
      require('substitute').setup {}
      vim.keymap.set('n', '<leader>r', require('substitute').operator, { noremap = true })
      vim.keymap.set('n', '<leader>rs', require('substitute').line, { noremap = true })
      vim.keymap.set('n', '<leader>rS', require('substitute').eol, { noremap = true })
      vim.keymap.set('x', '<leader>r', require('substitute').visual, { noremap = true })
    end,
  },

  {
    'folke/tokyonight.nvim',
    config = function()
      vim.g.tokyonight_style = 'day'
      vim.g.tokyonight_sidebars = { 'qf', 'vista_kind', 'terminal', 'packer' }

      -- Change the "hint" color to the "orange" color, and make the "error" color bright red
      vim.g.tokyonight_colors = { hint = 'orange', error = '#ff0000' }
      vim.cmd [[colorscheme tokyonight]]
    end,
    enabled = false,
  },

  {
    'EdenEast/nightfox.nvim',
    -- config = function()
    --   vim.cmd("colorscheme dayfox")
    -- end,
    enabled = true,
    lazy = true,
  },

  {
    'savq/melange',
    config = function()
      vim.o.termguicolors = true
      vim.o.background = 'light'
      vim.cmd 'colorscheme melange'
    end,
    enabled = false,
  },

  {
    'sainnhe/gruvbox-material',
    config = function()
      vim.o.termguicolors = true
      vim.o.background = 'light'
      vim.g.gruvbox_material_better_performance = 1
      vim.g.gruvbox_material_enable_italic = 1
      vim.g.gruvbox_material_current_word = 'bold'
      vim.g.gruvbox_material_foreground = 'original'
      vim.g.gruvbox_material_background = 'hard'
      vim.g.gruvbox_material_show_eob = 0
      vim.g.gruvbox_material_dim_inactive_windows = 1
      vim.g.gruvbox_material_ui_contrast = 'high'
      require('config.gruvbox-material').setup()
      vim.cmd 'colorscheme gruvbox-material'
    end,
  },

  {
    'RRethy/vim-illuminate',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      require('illuminate').configure {
        -- nvim-treesitter.locals is currently unstable with newer Neovim releases.
        -- Keep illuminate on LSP/regex providers to avoid startup errors when opening files.
        providers = { 'lsp', 'regex' },
        should_enable = function(bufnr)
          return not is_bigfile(bufnr)
        end,
      }

      vim.keymap.set('n', '<leader>n', function()
        require('illuminate').goto_next_reference(true)
      end)
      vim.keymap.set('n', '<leader>N', function()
        require('illuminate').goto_prev_reference(true)
      end)
      -- vim.g.Illuminate_useDeprecated = 1
    end,
  },

  {
    'kosayoda/nvim-lightbulb',
    event = 'LspAttach',
    config = function()
      require 'config.lightbulb'
    end,
  },

  {
    'HiPhish/rainbow-delimiters.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      vim.g.rainbow_delimiters = {
        whitelist = treesitter_languages.rainbow,
        condition = function(bufnr)
          return not is_bigfile(bufnr)
        end,
      }
    end,
  },

  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    config = function()
      require('nvim-autopairs').setup {}
    end,
  },

  {
    'numToStr/Comment.nvim',
    event = 'VeryLazy',
    config = function()
      local comment_ft = require 'Comment.ft'
      local comment_utils = require 'Comment.utils'

      require('Comment').setup {
        pre_hook = function(ctx)
          local ok, parser = pcall(vim.treesitter.get_parser, vim.api.nvim_get_current_buf())
          if ok and parser then
            return nil
          end

          local cstr = comment_ft.get(vim.bo.filetype, ctx.ctype)
          if cstr then
            return cstr
          end

          if ctx.ctype == comment_utils.ctype.blockwise then
            error { msg = vim.bo.filetype .. " doesn't support block comments!" }
          end

          return vim.bo.commentstring
        end,
      }
      local opt = { expr = true, remap = true }
      -- Toggle using count
      vim.keymap.set('n', '<leader>cc', function()
        return vim.v.count == 0 and '<Plug>(comment_toggle_linewise_current)' or '<Plug>(comment_toggle_linewise_count)'
      end, opt)
      vim.keymap.set('n', '<leader>cb', function()
        return vim.v.count == 0 and '<Plug>(comment_toggle_blockwise_current)' or '<Plug>(comment_toggle_blockwise_count)'
      end, opt)

      -- Toggle in Op-pending mode
      vim.keymap.set('n', '<leader>cgc', '<Plug>(comment_toggle_linewise)')
      vim.keymap.set('n', '<leader>cgb', '<Plug>(comment_toggle_blockwise)')

      -- Toggle in VISUAL mode
      vim.keymap.set('x', '<leader>cc', '<Plug>(comment_toggle_linewise_visual)')
      vim.keymap.set('x', '<leader>cb', '<Plug>(comment_toggle_blockwise_visual)')
    end,
  },

  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    config = function()
      require('which-key').setup {
        preset = 'helix',
        plugins = {
          presets = {
            operators = false,
          },
        },
      }
    end,
    enabled = true,
  },

  { 'meznaric/key-analyzer.nvim', event = 'VeryLazy', opts = {} },

  -- clipboard over ssh through tmux
  {
    'ojroques/nvim-osc52',
    config = function()
      require 'config.osc52'
    end,
    enabled = false,
  },

  {
    'akinsho/toggleterm.nvim',
    version = '*',
    enabled = true,
    cmd = { 'ToggleTerm', 'TermExec' },
    keys = {
      {
        '<C-s>',
        function()
          require('toggleterm').toggle()
        end,
        mode = { 'n', 't' },
        desc = 'Toggle terminal',
      },
    },
    config = function()
      require 'config.toggleterm'
    end,
  },

  {
    'rebelot/terminal.nvim',
    enabled = false,
    config = function()
      local terminal = require 'terminal'
      terminal.setup {
        layout = { open_cmd = 'float' },
      }
      vim.api.nvim_create_autocmd({ 'WinEnter', 'BufWinEnter', 'TermOpen' }, {
        callback = function(args)
          if vim.startswith(vim.api.nvim_buf_get_name(args.buf), 'term://') then
            vim.cmd 'startinsert'
          end
        end,
      })

      local active_terminals = require 'terminal.active_terminals'

      vim.keymap.set({ 'n', 't' }, '<c-s>', function()
        if active_terminals:len() > 0 then
          terminal.toggle()
        else
          local default_shell = vim.fn.getenv 'SHELL' or 'bash'
          terminal.run(default_shell)
        end
      end)

      vim.api.nvim_create_autocmd('TermOpen', {
        callback = function()
          local opts = { buf = 0 }
          vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
        end,
      })

      vim.api.nvim_create_autocmd('TermEnter', {
        callback = function()
          vim.o.background = 'dark'
        end,
      })

      vim.api.nvim_create_autocmd('TermLeave', {
        callback = function()
          vim.o.background = 'light'
          vim.cmd 'hi Search guibg=None guifg=#ff2222'
          vim.cmd 'hi CurSearch guibg=None guifg=#ff0000 gui=bold'
          vim.cmd 'hi HlSearchNear guibg=None guifg=#ff0000'
          vim.cmd 'hi HlSearchLens guibg=None guifg=#bbbbbb'
          vim.cmd 'hi HlSearchLensNear guibg=None guifg=#888888'
        end,
      })
    end,
  },

  {
    'nat-418/boole.nvim',
    event = 'VeryLazy',
    config = function()
      require('boole').setup {
        mappings = {
          increment = '<C-a>',
          decrement = '<C-x>',
        },
        allow_caps_additions = {
          { 'enable', 'disable' },
        },
      }
    end,
  },

  {
    'MeanderingProgrammer/render-markdown.nvim',
    name = 'render-markdown',
    cmd = 'RenderMarkdown',
    dependencies = { 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons
    init = function()
      vim.g.render_markdown_config = {
        enabled = false,
        file_types = render_markdown_filetypes,
        -- anti_conceal = {
        --   enabled = false,
        -- },
        html = {
          -- render_modes = true,
          tag = {
            kbd = {
              scope_highlight = 'RenderMarkdownKeycap',
            },
          },
        },
      }
    end,
    config = function()
      if vim.fn.hlID 'RenderMarkdownKeycap' == 0 then
        vim.api.nvim_set_hl(0, 'RenderMarkdownKeycap', { link = 'Visual' })
      end

      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains(render_markdown_filetypes, vim.bo[buf].filetype) then
          vim.api.nvim_exec_autocmds('FileType', { group = 'RenderMarkdown', buffer = buf, modeline = false })
        end
      end
    end,
  },

  {
    'LunarVim/bigfile.nvim',
    config = function()
      local disable_matchup = {
        name = 'matchup',
        disable = function(bufnr)
          vim.b[bufnr].matchup_matchparen_enabled = 0
          vim.b[bufnr].matchup_matchparen_fallback = 0
          vim.b[bufnr].matchup_treesitter_enabled = false
        end,
      }

      require('bigfile').setup {
        filesize = 2, -- size of the file in MiB, the plugin round file sizes to the closest MiB
        pattern = function(bufnr)
          local filetype = vim.filetype.match { buf = bufnr }
          if filetype ~= 'go' then
            return false
          end

          local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(bufnr))
          return stat ~= nil and stat.size >= 512 * 1024
        end,
        features = {
          'indent_blankline',
          'illuminate',
          'lsp',
          'treesitter',
          'syntax',
          disable_matchup,
          'vimopts',
        },
      }
    end,
  },

  {
    'rcarriga/nvim-notify',
    event = 'VeryLazy',
    config = function()
      local notify = require 'notify'
      notify.setup { timeout = 2000 }
      vim.notify = notify
    end,
  },

  {
    'folke/noice.nvim',
    event = 'VeryLazy',
    dependencies = {
      'MunifTanjim/nui.nvim',
      'rcarriga/nvim-notify',
    },
    config = function()
      require('noice').setup {
        cmdline = {
          view = 'cmdline',
          format = {
            cmdline = false,
            search_down = false,
            search_up = false,
            filter = false,
            help = false,
            lua = false,
          },
        },
        messages = {
          view_search = false,
        },
        lsp = {
          signature = {
            enabled = false,
          },
        },
      }
    end,
  },

  {
    'rachartier/tiny-code-action.nvim',
    dependencies = {
      { 'nvim-lua/plenary.nvim' },
      { 'nvim-telescope/telescope.nvim' },
    },
    keys = {
      {
        '<leader>ca',
        function()
          require('tiny-code-action').code_action()
        end,
        mode = { 'n', 'x' },
        desc = 'Code action',
      },
    },
    config = function()
      require('tiny-code-action').setup {}
    end,
  },

  {
    'MagicDuck/grug-far.nvim',
    cmd = 'GrugFar',
    keys = {
      {
        '<leader>sr',
        function()
          local grug = require 'grug-far'
          grug.open {
            engine = 'ripgrep',
          }
        end,
        mode = { 'n', 'v' },
        desc = 'Search and Replace(rg)',
      },
      {
        '<leader>sa',
        function()
          local grug = require 'grug-far'
          grug.open {
            engine = 'astgrep',
          }
        end,
        mode = { 'n', 'v' },
        desc = 'Search and Replace(ast-grep)',
      },
    },

    config = function()
      require('grug-far').setup {}
    end,
  },

  {
    'rmagatti/goto-preview',
    keys = {
      {
        'gp',
        function()
          require('goto-preview').goto_preview_definition()
        end,
        desc = 'Preview definition',
      },
      {
        'gP',
        function()
          require('goto-preview').close_all_win()
        end,
        desc = 'Close preview windows',
      },
    },
    config = function()
      require('goto-preview').setup {
        default_mappings = false,
      }
    end,
  },

  {
    'yetone/avante.nvim',
    enabled = false,
    event = 'VeryLazy',
    lazy = false,
    version = false, -- set this if you want to always pull the latest change
    opts = {
      provider = 'deepseek',
      vendors = {
        deepseek = {
          __inherited_from = 'openai',
          api_key_name = 'DEEPSEEK_API_KEY',
          endpoint = 'https://api.deepseek.com',
          model = 'deepseek-coder',
          temperature = 0,
        },
      },
      -- add any opts here
    },
    keys = {
      {
        '<leader>v',
        mode = { 'n', 'x', 'v' },
        function()
          require('avante').toggle()
        end,
        desc = 'Avante.Toggle',
      },
    },
    -- if you want to build from source then do `make BUILD_FROM_SOURCE=true`
    build = 'make',
    -- build = "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false" -- for windows
    dependencies = {
      'stevearc/dressing.nvim',
      'nvim-lua/plenary.nvim',
      'MunifTanjim/nui.nvim',
      --- The below dependencies are optional,
      -- 'hrsh7th/nvim-cmp', -- autocompletion for avante commands and mentions
      'nvim-tree/nvim-web-devicons', -- or echasnovski/mini.icons
      -- 'zbirenbaum/copilot.lua', -- for providers='copilot'
      {
        -- support for image pasting
        'HakonHarnes/img-clip.nvim',
        event = 'VeryLazy',
        opts = {
          -- recommended settings
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = {
              insert_mode = true,
            },
            -- required for Windows users
            use_absolute_path = true,
          },
        },
      },
    },
  },

  {
    'olimorris/codecompanion.nvim',
    enabled = false,
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    opts = {
      strategies = {
        chat = {
          adapter = 'ollama',
        },
        inline = {
          adapter = 'ollama',
        },
      },
      adapters = {
        ollama = function()
          return require('codecompanion.adapters').extend('openai_compatible', {
            env = {
              url = 'https://api.deepseek.com',
              api_key = os.getenv 'DEEPSEEK_API_KEY',
              chat_url = '/chat/completions', -- optional: default value, override if different
            },
          })
        end,
      },
    },
  },

  {
    'folke/snacks.nvim',
    opts = {
      picker = {
        win = {
          input = {
            keys = {
              ['<C-O>'] = { 'close', mode = { 'n', 'i' } },
              ['<c-x>'] = { 'edit_split', mode = { 'i', 'n' } },
              ['<c-]>'] = { 'edit_vsplit', mode = { 'i', 'n' } },
            },
          },
        },
      },
    },
    keys = {
      {
        '<C-p>',
        function()
          Snacks.picker.smart {
            multi = { 'recent', 'files' },
            -- layout = 'telescope',
            format = 'file', -- use `file` format for all sources
            matcher = {
              cwd_bonus = true, -- boost cwd matches
              frecency = true, -- use frecency boosting
              sort_empty = true, -- sort even when the filter is empty
              fuzzy = true,
              smartcase = true,
            },
            transform = 'unique_file',
            filter = { cwd = true },
          }
        end,
        desc = 'Smart Find Files',
      },
    },
  },

  {
    'robitx/gp.nvim',
    enabled = false,
    config = function()
      local conf = {
        providers = {
          openai = {
            endpoint = 'https://api.deepseek.com/chat/completions',
            secret = os.getenv 'DEEPSEEK_API_KEY',
          },
        },

        default_command_agent = 'deepseek',
        default_chat_agent = 'deepseek',
        agents = {
          {
            provider = 'openai',
            name = 'deepseek',
            chat = true,
            command = true,
            model = { model = 'deepseek-chat', temperature = 0, top_p = 0.2 },
            system_prompt = require('gp.defaults').chat_system_prompt,
            disable = false,
          },
        },
      }
      require('gp').setup(conf)
    end,
  },

  -- plantUML preview for .uml
  'aklt/plantuml-syntax',
  { 'scrooloose/vim-slumlord', ft = 'plantuml' },
}
