# nvim

Personal Neovim configuration. Plugins are managed with
[lazy.nvim](https://github.com/folke/lazy.nvim), and language servers and linters
are installed through [mason.nvim](https://github.com/mason-org/mason.nvim).

## Prerequisites

### Required

| Tool | Why |
| --- | --- |
| **Neovim ≥ 0.11** | Uses the `vim.lsp.config()` API added in 0.11. Developed against 0.12.4. |
| **git** | `lazy_init.lua` bootstraps lazy.nvim by cloning it on first launch. |
| **C compiler** (`cc`/`clang`/`gcc`) **and `make`** | Builds `telescope-fzf-native` and compiles nvim-treesitter parsers. |
| **curl**, **unzip**, **tar**, **gzip** | Mason uses these to fetch and unpack packages. |
| **ripgrep** (`rg`) | Required by Telescope's `live_grep`. |
| **A Nerd Font** in your terminal | File icons via `nvim-web-devicons` and `mini.icons`. |

### Required for specific languages

| Tool | Needed for |
| --- | --- |
| **Node.js + npm** | The `ts_ls`, `pyright`, and `eslint_d` packages Mason installs are npm-based. |

Optional: **fd** makes Telescope's `find_files` faster (it falls back to other
methods when absent).

### Lua linting uses selene, not luacheck

Lua is linted with [selene](https://github.com/Kampfkarren/selene) rather than
luacheck, so that every linter in this config comes from Mason with no manual
step on any platform. Mason's luacheck is a luarocks package pinned at 1.1.0 —
a build that crashes against Lua 5.5 — and Mason has no luarocks of its own to
build it with, so it would have meant installing luarocks and a Lua toolchain by
hand on both macOS and Ubuntu. selene ships as a prebuilt binary and needs
neither.

Two files at the repo root configure it:

- `selene.toml` — selects the std below and allows `mixed_table`, which fires on
  every lazy.nvim plugin spec (the repo string is a positional entry next to
  named keys like `opts`), making it noise here.
- `vim.yml` — a std with `base: lua51` (Neovim embeds LuaJIT) that exposes `vim`
  as an opaque global, so the API does not need enumerating.

Linting degrades gracefully: any linter whose executable is missing from `PATH`
is skipped rather than raising an error, so a partial setup still works.

## Install

```sh
git clone https://github.com/jshyunbin/nvim ~/.config/nvim
nvim
```

On first launch lazy.nvim clones itself, installs the plugins, and Mason pulls
down the language servers and linters listed below. Treesitter parsers compile
in the background — expect the first start to take a while.

### Installed automatically by Mason

- **Language servers:** `lua_ls`, `ts_ls`, `pyright`, `protols`
- **Linters:** `selene`, `eslint_d`, `ruff`, `golangci-lint`, `protolint`

## Layout

```
init.lua                  entry point; requires the jshyunbin module
filetype.lua              extra filetype mappings (.pbtxt, .expr)
selene.toml               selene config for linting this repo's own Lua
vim.yml                   selene std describing Neovim's runtime
lua/jshyunbin/
  init.lua                sets <leader>, loads options and lazy
  options.lua             editor options
  lazy_init.lua           lazy.nvim bootstrap and setup
  lazy/                   one file per plugin spec
    catppuccin.lua        colorscheme (mocha)
    devicon.lua           nvim-web-devicons
    lint.lua              nvim-lint + mason-nvim-lint
    lspconfig.lua         nvim-lspconfig + mason-lspconfig, LSP keymaps
    mason.lua             mason.nvim
    oil.lua               oil.nvim file explorer
    telescope.lua         telescope.nvim + fzf-native
    treesitter.lua        nvim-treesitter
```

## Keymaps

Leader is `<Space>`.

### Telescope

| Key | Action |
| --- | --- |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fh` | Help tags |
| `<leader>fc` | Fuzzy find in current buffer |

### LSP (bound on attach)

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gr` | References |
| `K` | Hover |
| `<leader>rn` | Rename |
| `<leader>ca` | Code action (normal and visual) |
| `<leader>cf` | Format buffer |

### Linting

| Key | Action |
| --- | --- |
| `<leader>ll` | Lint the current file |

Linting also runs automatically on `BufReadPost`, `BufWritePost`, and
`InsertLeave`.

### Files

`oil.nvim` is loaded eagerly and takes over directory buffers
(`default_file_explorer`), so `nvim .` or `:e src/` opens Oil instead of netrw.
`:Oil` opens it explicitly. Inside an Oil buffer, `-` goes to the parent
directory and `<CR>` opens the entry under the cursor; there is no global
mapping to open Oil from an ordinary buffer.

## Options

4-space indentation with `expandtab`, and absolute line numbers. See
`lua/jshyunbin/options.lua`.
