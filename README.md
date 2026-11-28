# Neovim Configuration

A Lua-based Neovim configuration using lazy.nvim for plugin management.

## Requirements

- Neovim >= 0.12.0 (built with LuaJIT)
- Git >= 2.19.0
- CMake, make, GCC/Clang (for telescope-fzf-native)
- ripgrep (`rg`) and ast-grep (`ast-grep`) (for grug-far search/replace)
- `tree-sitter-cli` >= 0.26.1 (required for `:TSInstall*` / `:TSUpdate*`)
- Node.js (for LSP servers and formatters)
- A Nerd Font (optional, for icons)

## Installation

```bash
git clone https://github.com/hmgle/nvim.git ~/.config/nvim
nvim
```

Install `tree-sitter-cli` 0.26.1 or later before running `:TSInstall*` or `:TSUpdate*`.
Package manager installs are preferred over `npm`.

Debian 13 (trixie) ships [`tree-sitter-cli` 0.22.6](https://packages.debian.org/trixie/tree-sitter-cli).
Use Cargo below or install a [Tree-sitter release binary](https://github.com/tree-sitter/tree-sitter/releases)
as `tree-sitter` on `PATH`.

```bash
# Arch Linux
sudo pacman -S tree-sitter-cli

# macOS (Homebrew)
brew install tree-sitter-cli

# Rust toolchain fallback
cargo install --locked tree-sitter-cli
```

Check that the CLI found on `PATH` reports version 0.26.1 or later.

```bash
tree-sitter --version
```

Plugins install automatically on first launch. Mason automatically enables LSP
servers that are already installed; use `:Mason` to install or remove servers.

Tree-sitter runtime now uses Neovim 0.12 built-ins for parsing/highlighting, while
`nvim-treesitter` `main` and `nvim-treesitter-textobjects` are kept only as third-party
asset sources for parsers and query files.

### Tree-sitter Assets

- Third-party queries come from the plugin runtime paths of
  `nvim-treesitter` and `nvim-treesitter-textobjects`.
- Parsers are installed into `stdpath("data") .. "/treesitter"` via
  `install_dir`, not into the plugin checkout itself.
- `queries/` in this repo is reserved for local overrides only. At the moment it
  contains a single Neovim 0.12 compatibility override for Markdown injections.

On a new machine, restore the locked plugin versions.

```bash
nvim --headless "+Lazy! restore" +qa
```

To update the plugin checkouts later, run the following command.

```bash
nvim --headless "+Lazy! update nvim-treesitter nvim-treesitter-textobjects" +qa
```

After either operation, synchronize the parsers with the checked-out queries.
This step repairs incomplete installations, updates existing parsers, and checks
that the expected parser and query files are present.
If a backup restored a query link as a directory, sync accepts it when its
`.scm` files match the checkout byte for byte. If the files differ, or a
parser rebuild reports `EEXIST` at that directory, move it outside the
installation's `queries/` directory and rerun sync.
It exits nonzero on failure and can be rerun even if the plugin checkout is
already at the required revision.

```bash
nvim_config="${XDG_CONFIG_HOME:-$HOME/.config}/${NVIM_APPNAME:-nvim}"
nvim --headless -u "$nvim_config/init.lua" -l "$nvim_config/scripts/sync-treesitter.lua"
```

If `tree-sitter` is missing from `PATH` or older than 0.26.1, startup skips
automatic parser installation. Lazy warns when it skips a parser update.
Install a supported CLI, restart Neovim to install missing parsers, then run
`:TSUpdate` to sync existing parsers. Once it finishes, restart Neovim to load
the rebuilt parsers. If the buffer's highlight query fails to load, the buffer
uses Vim syntax highlighting when enabled. Tree-sitter skips failed highlight
queries for injected languages such as Markdown code fences.
If `:TSUpdate` fails with `ENOENT ... 'tree-sitter'`, check the `PATH` used to
launch Neovim.

If we need to patch an upstream query for Neovim behavior, prefer adding the smallest possible
override file under this repo's `queries/` instead of vendoring the whole upstream query tree.

### Terminal Startup

If Neovim reports `E1568`, the terminal did not answer its startup probe. Try
`NVIM_NOTTYFAST=1 nvim README.md` in that terminal. For affected shells, set
`NVIM_NOTTYFAST=1` in the shell environment before starting Neovim; setting it in
`init.lua` is too late (`:help 'ttyfast'`).

## Directory Structure

```
~/.config/nvim/
├── init.lua              # Entry point, lazy.nvim bootstrap
├── lazy-lock.json        # Plugin version lock
├── after/
│   └── lsp/              # Local LSP overrides merged after upstream/default configs
├── lua/
│   ├── basic.lua         # Core settings (leader, encoding, etc.)
│   ├── options.lua       # Additional options and keymaps
│   ├── utils.lua         # Shared helpers
│   ├── plugins.lua       # Plugin specifications
│   └── config/           # Individual plugin configs
│       ├── lspconf.lua
│       ├── telescope.lua
│       ├── conform.lua
│       ├── lint.lua
│       └── ...
└── viml/
    └── conf.vim          # Legacy VimScript
```

### Runtimepath And `after/`

Neovim loads runtime files from every directory on `'runtimepath'`.
For a given runtime namespace such as `syntax/`, `ftplugin/`, or `lsp/`,
matching files under `after/` are loaded later and therefore win as overrides.

This config uses that mechanism in two places:

- `after/syntax/...` for highlight overrides that should apply after the colorscheme or plugin syntax files.
- `after/lsp/<server>.lua` for per-server LSP overrides that should apply after upstream `lsp/<server>.lua` configs provided by Neovim or plugins.

You do not need to `require()` files under `after/` manually. If the directory is
on `'runtimepath'`, Neovim discovers and loads them automatically when the
corresponding feature is resolved.

## Key Bindings

Leader key is `,` (comma).

### Navigation

| Key                                                                 | Mode          | Action                   |
| ------------------------------------------------------------------- | ------------- | ------------------------ |
| <kbd>Ctrl</kbd>+<kbd>h</kbd>/<kbd>j</kbd>/<kbd>k</kbd>/<kbd>l</kbd> | Normal        | Window navigation        |
| <kbd>gt</kbd> / <kbd>gT</kbd>                                       | Normal        | Next/Previous buffer     |
| <kbd>Alt</kbd>+<kbd>1</kbd> to <kbd>Alt</kbd>+<kbd>9</kbd>          | Normal        | Jump to buffer by number |
| <kbd>s</kbd>                                                        | Normal/Visual | Flash jump               |
| <kbd>S</kbd>                                                        | Normal        | Flash treesitter jump    |
| <kbd>r</kbd>                                                        | Operator      | Flash remote operation   |
| <kbd>Ctrl</kbd>+<kbd>u</kbd> / <kbd>Ctrl</kbd>+<kbd>d</kbd>         | Normal/Visual | Treewalker up/down       |
| <kbd>,</kbd><kbd>h</kbd> / <kbd>,</kbd><kbd>l</kbd>                 | Normal/Visual | Treewalker out/in        |

#### Flash remote operations

Flash remote is only active in operator-pending mode. Start with an operator,
press <kbd>r</kbd>, choose a Flash label at the remote location, then finish
with a normal motion or text object.

Examples:

| Keys                               | Action                                             |
| ---------------------------------- | -------------------------------------------------- |
| <kbd>y</kbd><kbd>r</kbd>...<kbd>iw</kbd> | Yank the remote inner word selected after Flash    |
| <kbd>d</kbd><kbd>r</kbd>...<kbd>ap</kbd> | Delete the remote paragraph selected after Flash   |
| <kbd>c</kbd><kbd>r</kbd>...<kbd>$</kbd>  | Change from the remote target through end of line  |
| <kbd>y</kbd><kbd>r</kbd>...<kbd>S</kbd>  | Use Flash treesitter after remote targeting        |

### Search

| Key                                                                          | Mode   | Action                          |
| ---------------------------------------------------------------------------- | ------ | ------------------------------- |
| <kbd>Ctrl</kbd>+<kbd>p</kbd>                                                 | Normal | Smart file picker (snacks.nvim) |
| <kbd>,</kbd><kbd>f</kbd><kbd>f</kbd>                                         | Normal | Find files                      |
| <kbd>,</kbd><kbd>f</kbd><kbd>g</kbd> or <kbd>,</kbd><kbd>f</kbd><kbd>l</kbd> | Normal | Live grep                       |
| <kbd>,</kbd><kbd>f</kbd><kbd>b</kbd>                                         | Normal | Fuzzy find in current buffer    |
| <kbd>,</kbd><kbd>f</kbd><kbd>z</kbd>                                         | Normal | Frecency/smart file finder      |
| <kbd>,</kbd><kbd>f</kbd><kbd>r</kbd>                                         | Normal | Resume last telescope           |
| <kbd>,</kbd><kbd>f</kbd><kbd>s</kbd>                                         | Normal | Tree-sitter symbols             |
| <kbd>,</kbd><kbd>s</kbd><kbd>s</kbd>                                         | Normal | LSP document symbols            |
| <kbd>,</kbd><kbd>s</kbd><kbd>S</kbd>                                         | Normal | LSP workspace symbols           |
| <kbd>,</kbd><kbd>f</kbd><kbd>q</kbd> / <kbd>,</kbd><kbd>f</kbd><kbd>Q</kbd>   | Normal | Quickfix list/history           |
| <kbd>,</kbd><kbd>f</kbd><kbd>d</kbd>                                         | Normal | Diagnostics                     |
| <kbd>,</kbd><kbd>f</kbd><kbd>n</kbd>                                         | Normal | Notification history            |
| <kbd>,</kbd><kbd>b</kbd>                                                     | Normal | Buffers, most recently used first |
| <kbd>,</kbd><kbd>\*</kbd>                                                    | Normal | Grep word under cursor          |
| <kbd>,</kbd><kbd>Enter</kbd>                                                 | Normal | Clear search highlight          |

Inside Telescope pickers, use <kbd>Ctrl</kbd>+<kbd>j</kbd>/<kbd>k</kbd> to move,
<kbd>Ctrl</kbd>+<kbd>x</kbd> or <kbd>Ctrl</kbd>+<kbd>]</kbd> to open in a horizontal
or vertical split, and <kbd>Ctrl</kbd>+<kbd>q</kbd> to send all results to quickfix.
<kbd>Alt</kbd>+<kbd>q</kbd> sends only selected results.

### LSP

| Key                                                 | Mode          | Action                   |
| --------------------------------------------------- | ------------- | ------------------------ |
| <kbd>g</kbd><kbd>d</kbd>                            | Normal        | Go to definition         |
| <kbd>g</kbd><kbd>D</kbd>                            | Normal        | Go to declaration        |
| <kbd>g</kbd><kbd>i</kbd>                            | Normal        | Show implementations     |
| <kbd>g</kbd><kbd>r</kbd>                            | Normal        | Show references          |
| <kbd>g</kbd><kbd>h</kbd>                            | Normal        | Document symbols         |
| <kbd>g</kbd><kbd>s</kbd>                            | Normal        | Signature help           |
| <kbd>,</kbd><kbd>k</kbd>                            | Normal        | Hover                    |
| <kbd>,</kbd><kbd>r</kbd><kbd>n</kbd>                | Normal        | Rename                   |
| <kbd>,</kbd><kbd>c</kbd><kbd>a</kbd>                | Normal/Visual | Code actions             |
| <kbd>,</kbd><kbd>H</kbd>                            | Normal        | Toggle inlay hints       |
| <kbd>,</kbd><kbd>C</kbd>                            | Normal        | Toggle code lens         |
| <kbd>[</kbd><kbd>d</kbd> / <kbd>]</kbd><kbd>d</kbd> | Normal        | Previous/Next diagnostic |
| <kbd>g</kbd><kbd>l</kbd>                            | Normal        | All diagnostics          |
| <kbd>g</kbd><kbd>p</kbd>                            | Normal        | Preview definition       |
| <kbd>g</kbd><kbd>P</kbd>                            | Normal        | Close definition previews |
| <kbd>Ctrl</kbd>+<kbd>w</kbd> <kbd>d</kbd>           | Normal        | Definition in a split    |
| <kbd>,</kbd><kbd>g</kbd><kbd>t</kbd>                | Normal        | Go to type definition    |
| <kbd>,</kbd><kbd>g</kbd><kbd>f</kbd>                | Normal        | Format current buffer    |
| <kbd>g</kbd><kbd>c</kbd>                            | Normal        | Show incoming calls      |

### File Management

| Key                                                       | Mode   | Action                           |
| --------------------------------------------------------- | ------ | -------------------------------- |
| <kbd>,</kbd><kbd>c</kbd><kbd>p</kbd>                      | Normal | Copy relative path               |
| <kbd>,</kbd><kbd>c</kbd><kbd>P</kbd>                      | Normal | Copy absolute path               |
| <kbd>,</kbd><kbd>c</kbd><kbd>f</kbd>                      | Normal | Copy filename                    |
| <kbd>,</kbd><kbd>o</kbd>                                  | Normal | Close all buffers except current |
| <kbd>Ctrl</kbd>+<kbd>w</kbd> <kbd>Ctrl</kbd>+<kbd>e</kbd> | Normal | Toggle outline                   |
| <kbd>,</kbd><kbd>t</kbd><kbd>t</kbd>                      | Normal | Toggle file tree                 |
| <kbd>,</kbd><kbd>t</kbd><kbd>f</kbd>                      | Normal | Reveal file in tree              |

In the file tree, press <kbd>g</kbd><kbd>?</kbd> for all buffer-local mappings.
Common actions include <kbd>a</kbd> create, <kbd>r</kbd> rename, <kbd>d</kbd> trash,
<kbd>D</kbd> delete, <kbd>f</kbd> filter, and <kbd>H</kbd>/<kbd>I</kbd> toggle
dotfiles or git-ignored files.

### Editing

| Key                                                                         | Mode          | Action                              |
| --------------------------------------------------------------------------- | ------------- | ----------------------------------- |
| <kbd>p</kbd> / <kbd>P</kbd>                                                 | Normal/Visual | Paste (yanky enhanced)              |
| <kbd>Ctrl</kbd>+<kbd>n</kbd>                                                | Normal        | Cycle yank history                  |
| <kbd>,</kbd><kbd>y</kbd>                                                    | Normal        | Show yank history                   |
| <kbd>,</kbd><kbd>r</kbd>                                                    | Normal/Visual | Substitute operator                 |
| <kbd>,</kbd><kbd>r</kbd><kbd>s</kbd> / <kbd>,</kbd><kbd>r</kbd><kbd>S</kbd> | Normal        | Substitute line/to end of line      |
| <kbd>,</kbd><kbd>c</kbd><kbd>c</kbd> / <kbd>,</kbd><kbd>c</kbd><kbd>b</kbd> | Normal/Visual | Toggle line/block comment           |
| <kbd>Ctrl</kbd>+<kbd>a</kbd> / <kbd>Ctrl</kbd>+<kbd>x</kbd>                 | Normal        | Increment/Decrement (smart boolean) |
| <kbd>,</kbd><kbd>n</kbd> / <kbd>,</kbd><kbd>N</kbd>                         | Normal        | Next/Previous reference             |
| <kbd>,</kbd><kbd>L</kbd>                                                    | Normal        | Toggle automatic linting            |

### Search & Replace

| Key                                  | Mode          | Action                    |
| ------------------------------------ | ------------- | ------------------------- |
| <kbd>,</kbd><kbd>s</kbd><kbd>r</kbd> | Normal/Visual | Search/Replace (ripgrep)  |
| <kbd>,</kbd><kbd>s</kbd><kbd>a</kbd> | Normal/Visual | Search/Replace (ast-grep) |

`grug-far.nvim` opens an editable search/replace buffer. Use `,sr` for textual
or regular-expression searches and `,sa` for structural searches using
ast-grep patterns. Invoking either mapping from Visual mode pre-fills the
selected text; the ripgrep mapping also enables fixed-string matching.

Fill in `Search`, `Replace`, and optional filters, then review the live diff
before applying changes. (`Rules` replaces `Search` when using the optional
ast-grep rules engine.) `Files Filter` accepts globs such as `*.lua` or
`!vendor/**`; `Paths` limits the search roots; and `Flags` passes
engine-specific options. With ripgrep, result lines are editable and can be
synced back to source files. With either engine, use `Replace` to apply the
replacement expression across all matches.

The local leader is also comma, so these buffer-local grug-far actions use:

| Key                                  | Action                                      |
| ------------------------------------ | ------------------------------------------- |
| <kbd>,</kbd><kbd>r</kbd>             | Apply replacement to all matches            |
| <kbd>,</kbd><kbd>s</kbd>             | Sync all edited results (ripgrep only)        |
| <kbd>,</kbd><kbd>l</kbd>             | Sync result under cursor (ripgrep only)       |
| <kbd>,</kbd><kbd>v</kbd>             | Sync current result file (ripgrep only)       |
| <kbd>,</kbd><kbd>j</kbd>/<kbd>k</kbd> | Apply next/previous individual replacement  |
| <kbd>Enter</kbd>                     | Open the result under the cursor             |
| <kbd>Down</kbd>/<kbd>Up</kbd>        | Open next/previous result                    |
| <kbd>,</kbd><kbd>q</kbd>             | Send results to quickfix                     |
| <kbd>,</kbd><kbd>t</kbd>             | Open search history                          |
| <kbd>,</kbd><kbd>e</kbd>             | Switch between ripgrep and ast-grep engines  |
| <kbd>,</kbd><kbd>f</kbd>             | Refresh the search                           |
| <kbd>,</kbd><kbd>c</kbd>             | Close the grug-far buffer                    |
| <kbd>g</kbd><kbd>?</kbd>             | Show all available actions                   |

Use <kbd>Tab</kbd>/<kbd>Shift</kbd>+<kbd>Tab</kbd> to move between input fields.
For a linewise Visual selection that should constrain replacement to that exact
buffer range rather than pre-fill the search, run `:GrugFarWithin`.

### Terminal & Tools

| Key                          | Mode            | Action                    |
| ---------------------------- | --------------- | ------------------------- |
| <kbd>Ctrl</kbd>+<kbd>s</kbd> | Normal/Terminal | Toggle terminal           |
| <kbd>Esc</kbd>               | Terminal        | Exit terminal insert mode |
| <kbd>,</kbd><kbd>q</kbd>     | Normal          | Toggle quickfix           |

For SSH sessions inside tmux, see
[SSH + tmux Clipboard Safety](docs/ssh-tmux-clipboard.md). The remote provider
keeps Neovim yanks flowing to the outer terminal while avoiding automatic OSC 52
clipboard-read queries that can be misinterpreted by tmux.

For tmux-aware Fcitx5 Rime switching, including mixed local and SSH clients,
see [Input Method Switching](docs/input-method-switching.md).

### AI Integration

| Key                                                                         | Mode                   | Action               |
| --------------------------------------------------------------------------- | ---------------------- | -------------------- |
| <kbd>Ctrl</kbd>+<kbd>x</kbd>                                                | Normal/Insert/Terminal | Toggle Aider         |
| <kbd>,</kbd><kbd>a</kbd><kbd>s</kbd>                                        | Normal                 | Spawn Aider          |
| <kbd>,</kbd><kbd>a</kbd><kbd>Space</kbd>                                    | Normal                 | Toggle Aider         |
| <kbd>,</kbd><kbd>a</kbd><kbd>f</kbd> / <kbd>,</kbd><kbd>a</kbd><kbd>v</kbd> | Normal                 | Aider float/vertical |
| <kbd>,</kbd><kbd>a</kbd><kbd>l</kbd>                                        | Normal                 | Add file to Aider    |
| <kbd>,</kbd><kbd>a</kbd><kbd>d</kbd>                                        | Normal/Visual          | Ask Aider            |
| <kbd>,</kbd><kbd>a</kbd><kbd>m</kbd><kbd>\*</kbd>                           | Normal                 | Switch AI models     |

## Formatting (conform.nvim)

Format-on-save is enabled globally.

| Filetype              | Formatter                       |
| --------------------- | ------------------------------- |
| JavaScript/TypeScript | biome (fallback: prettier)      |
| CSS/HTML              | biome (fallback: prettier)      |
| JSON/JSONC            | biome-json (fallback: prettier) |
| Lua                   | stylua                          |
| Python                | isort + black                   |
| Go                    | goimports + gofumpt             |
| Rust                  | rustfmt                         |
| Shell                 | shfmt                           |
| YAML                  | yamlfix (fallback: prettier)    |

## Linting (nvim-lint)

Runs on BufEnter, BufWritePost, InsertLeave. Toggle with `,L`.

| Filetype              | Linter     |
| --------------------- | ---------- |
| JavaScript/TypeScript | biomejs    |
| Python                | ruff       |
| Shell                 | shellcheck |
| YAML                  | yamllint   |

Install `yamllint` with `:MasonInstall yamllint` or your package manager.
YAML buffers are checked synchronously for syntax errors after save-time
formatting, before writing. Syntax errors or a three-second validation timeout
abort the write; style diagnostics remain asynchronous. If `yamllint` is
unavailable, a warning is shown once and saving remains available.

Helm chart files under `templates/` skip YAML linting and write validation;
check their rendered YAML instead. Other templates can opt out of write
validation with `:lua vim.b.yaml_validate_on_save = false`. The `,L` toggle
only controls asynchronous diagnostics, not write validation.

With the plugins and `yamllint` installed, run the save regression checks with
`nvim --headless -u NONE -i NONE -l tests/yaml-save.lua`.

## LSP

Uses Mason + mason-lspconfig. Installed servers are enabled automatically, but
server installation is explicit through `:Mason`; this repository does not
maintain an `ensure_installed` list.

Global LSP behavior lives in `lua/config/lspconf.lua`. That file is responsible
for shared `on_attach` behavior, keymaps, completion capabilities, and
`vim.lsp.enable()`.

On Neovim 0.12, use `:checkhealth vim.lsp` to inspect LSP status. The legacy
`:LspInfo` alias is not guaranteed to exist because recent `nvim-lspconfig`
skips registering it when Neovim's built-in `:lsp` command is present.

This repository provides local overrides for:

- lua_ls (Lua)
- clangd (C/C++)
- gopls (Go, with gofumpt and staticcheck)

Other servers, such as pyright and rust_analyzer, use their upstream
nvim-lspconfig definitions when installed through Mason.

### Adding Or Overriding A Server

Neovim 0.12 resolves server configs in this order:

1. `vim.lsp.config('*', ...)`
2. `lsp/<server>.lua`
3. `after/lsp/<server>.lua`
4. later `vim.lsp.config('<server>', ...)` calls

In practice, use this repo's layout like this:

- Put shared behavior in `lua/config/lspconf.lua`.
- Put repo-local server settings in `after/lsp/<server>.lua`.
- Use `lsp/<server>.lua` only if you intentionally want to define a base config rather than a local override layer.

Examples:

- Add `after/lsp/ts_ls.lua` if this repo needs TypeScript-specific settings.
- Keep keymaps and attach-time toggles out of `after/lsp/*.lua`; those belong in `lua/config/lspconf.lua`.
- If a plugin or upstream config already provides `lsp/<server>.lua`, this repo's `after/lsp/<server>.lua` will override it without needing to fork the original file.

Project-local overrides are also possible in a checked-out project via
`.nvim/lsp/<server>.lua`, which is useful when a specific repository needs a
different root marker or command line.

## Theme

Default: Gruvbox Material (light mode)

Alternative themes available but disabled: Nightfox, TokyoNight, Melange.

## AI Setup

### GitHub Copilot

```
:Copilot enable
:Copilot auth
:Copilot disable
```

Copilot is opt-in for each Neovim session. It is integrated with blink.cmp
completion after `:Copilot enable`, and stays unloaded during normal file opens
and status/auth commands.

### Aider

```bash
pip install aider-chat
export DEEPSEEK_API_KEY="your-key"
```

## Troubleshooting

```vim
:Lazy              " Plugin manager
:Lazy update       " Update plugins
:Mason             " LSP server manager
:checkhealth vim.lsp " LSP status
:checkhealth       " General health check
:Lazy profile      " Profile startup
```

## Performance

- Lazy loading for most plugins
- bigfile.nvim disables expensive features for files that round to >=2 MiB
  (effectively >=1.5 MiB) and Go files >=100 KiB while preserving filetype detection
- go.nvim skips loading for Go files >=100 KiB
