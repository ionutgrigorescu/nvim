# Neovim Configuration

Welcome to this comprehensive Neovim configuration! It needs **Neovim 0.12+**, and is powered by the modern and fast `lazy.nvim` plugin manager. Everything outside Neovim can come from conda (see [Requirements](#-requirements)). The configuration is modularized via a clean Lua directory structure, optimizing readability, performance, and customizability.

## Directory Structure
- `init.lua` - The entry point which bootstraps `lazy.nvim` and loads all other settings.
- `lua/config/` - Contains core Neovim settings (`options.lua`, `keymaps.lua`, `autocmds.lua`).
- `lua/plugins/` - Modular configuration files for each installed plugin.
- `environment.yml` - The external tools as a conda environment; `conda-check.sh` trims it to what your channels have and your machine lacks.

### Optional private layer
`init.lua` also loads a second folder when it exists: `~/.config/nvim-private` (or `$NVIM_PRIVATE`). Its `lua/private/init.lua` runs before the plugins load, and `lua/private/plugins/*.lua` are extra plugin specs merged with these. Use it for machine- or person-specific plugins that don't belong in a shared config. The lists that other files may extend (treesitter `languages` / `filetypes` / `register`, which-key `spec`, telescope `defaults.file_ignore_patterns`, overseer `templates_extra`, render-markdown `file_types`) are in each plugin's `opts`, so a private spec extends them with an opts function:

```lua
-- ~/.config/nvim-private/lua/private/plugins/example.lua
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts) table.insert(opts.languages, "go") end,
  },
}
```

With the private layer present, its plugins are pinned in its own `lazy-lock.json`, so this repo's lock file only lists the plugins of this config.

---

## 📦 Requirements

Everything outside Neovim (ripgrep, node, the language servers, black/isort, debugpy, the Python provider) is in **[environment.yml](environment.yml)**, installable with conda from the channels configured on your machine. **[DEPS.md](DEPS.md)** explains it, lists the optional tools (each feature that needs one switches on when the tool is found) and has a check script. **[FONTS.md](FONTS.md)** covers the icon font, on Windows, macOS and Linux.

---

## 🔌 Installed Plugins & Their Functions

The plugin ecosystem is curated for modern development (particularly Python and DevOps) while retaining high performance.

### Plugin Management & Syntax
- **[lazy.nvim](https://github.com/folke/lazy.nvim)**: A fast, modern plugin manager.
- **[nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)**: Structural syntax highlighting, syntax-aware folding and parsing (Python, YAML, Markdown, Bash, Lua, Vim, JSON, TOML, Dockerfile, git). Installing parsers needs the `tree-sitter` CLI and a C compiler; without the CLI, `scripts/ts-shim/tree-sitter` stands in for it and compiles the grammars with the C compiler (`$CC` or `cc`). Without a compiler, only the parsers bundled with Neovim (Lua, Vim, help, Markdown, C, queries) are used and other filetypes keep regex highlighting and indent folding.
- **[nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects)**: Function / class / argument text objects (`af`, `if`, `ac`, `ic`, `aa`, `ia`) and motions (`]f`, `[f`, `]k`, `[k`).

### LSP & Autocompletion
- **Language servers** through Neovim's own LSP client, started for `pyright` (or `pylsp` when pyright isn't installed), `ruff` and `bashls` when their programs are on `PATH` (conda installs them) (bash-language-server: completion of commands/builtins/variables, man-page hover, `gd` on functions, shellcheck diagnostics for `sh`/`bash`/`zsh`). pyright is pointed at the project environment automatically: the one activated before starting Neovim (`$VIRTUAL_ENV`, or a conda environment other than `base`), else the nearest `venv`/`.venv`/`env`/`.env` directory searching upward from the file, then the LSP root and the cwd (`<leader>vs` overrides). Without this, pyright falls back to the `python` on PATH and project imports show as unresolved whenever the LSP root (e.g. a parent git repo) is not the directory holding the venv.
- **[nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)**: Native Neovim LSP integration.
- **[nvim-cmp](https://github.com/hrsh7th/nvim-cmp)**: The completion engine providing intelligent autocomplete recommendations.
- **[LuaSnip](https://github.com/L3MON4D3/LuaSnip)** + **[friendly-snippets](https://github.com/rafamadriz/friendly-snippets)**: Snippet engine and community snippet collection, exposed through nvim-cmp (`<Tab>` / `<S-Tab>` to expand and jump).
- **[conform.nvim](https://github.com/stevearc/conform.nvim)**: On-demand formatting. Python: `isort --profile black` then `black` (ruff is kept for linting only). Shell: `shfmt`. Other filetypes fall back to the language server.

### Navigation, UI & Utilities
- **[which-key.nvim](https://github.com/folke/which-key.nvim)**: Pops up the available continuations after pressing `<leader>` (or any prefix) and pausing.
- **[nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua)**: A fast and customizable file explorer tree.
- **[telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)**: Highly extensible fuzzy finder over lists (files, buffers, live grep). With **telescope-fzf-native** (native sorter, fzf syntax: `'exact`, `^prefix`, `suffix$`, `!not`) and **telescope-ui-select** (LSP code actions etc. open in a Telescope dropdown).
- **[lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)**: A blazing fast and easy to configure statusline, showing git branch/diff, diagnostics and the attached LSP clients.
- **[aerial.nvim](https://github.com/stevearc/aerial.nvim)**: A code outline window for navigating functions and classes, from the treesitter parser (the language server for filetypes without one).
- **[todo-comments.nvim](https://github.com/folke/todo-comments.nvim)**: Highlight and search for TODO, HACK, BUG comments.
- **[rainbow-delimiters.nvim](https://github.com/HiPhish/rainbow-delimiters.nvim)**: Rainbow parenthesis and delimiter highlighting.
- **[indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim)**: Indent guides with current-scope highlighting.

### Git & VCS
- **[vim-fugitive](https://github.com/tpope/vim-fugitive)** & **[vim-rhubarb](https://github.com/tpope/vim-rhubarb)**: Premier Git integration inside Neovim.
- **[gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)**: Git diff signs in the gutter, hunk staging/reset/preview, line blame and hunk navigation.
- **[diffview.nvim](https://github.com/sindrets/diffview.nvim)**: Side-by-side diffs of the working tree or any revision, file/branch history, and a three-pane merge tool.
- **lazygit** (via toggleterm, when `lazygit` is installed): the full git TUI in a floating window (`<leader>gl`).
- **[diffconflicts](https://github.com/whiteinge/diffconflicts)**, **[vim-merginal](https://github.com/idanarye/vim-merginal)**, **[tig-explorer.vim](https://github.com/iberianpig/tig-explorer.vim)**: Extra Git management and conflict resolution tools.

### Editing & Text Objects
- **[nvim-surround](https://github.com/kylechui/nvim-surround)**: Treesitter-aware manipulation of quoting and parenthesizing (`ys`, `cs`, `ds`).
- **[vim-visual-multi](https://github.com/mg979/vim-visual-multi)**: Multiple cursors for Neovim.
- **[vim-python-docstring](https://github.com/pixelneo/vim-python-docstring)**: Auto-generate Python docstrings.
- **[vim-illuminate](https://github.com/RRethy/vim-illuminate)**: Highlights the other occurrences of the symbol under the cursor (LSP / treesitter aware); `]r` / `[r` jump between them.
- **[treesj](https://github.com/Wansmer/treesj)**: `<leader>j` toggles a call, list, dict or signature between one line and one item per line (treesitter-based). Python calls get a trailing comma when split, so black keeps the exploded layout.
- **[inc-rename.nvim](https://github.com/smjonas/inc-rename.nvim)**: LSP rename with a live preview of every occurrence while you type (`grn`).
- **[nvim-bqf](https://github.com/kevinhwang91/nvim-bqf)**: Better quickfix window: floating preview of the entry under the cursor, `zf` fzf filtering, `zn`/`zN` keep/drop signed entries.
- **[snacks.nvim](https://github.com/folke/snacks.nvim)** (`bigfile` module only): files over 10 MB open with `filetype=bigfile`, so treesitter, LSP, csvview, illuminate and folding stay off and the buffer opens instantly. Huge TSV / VCF / FASTA files are safe to open.

### Python Debugging & Environments
- **[nvim-dap](https://github.com/mfussenegger/nvim-dap)** + **[nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui)** + **[nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python)**: In-editor debugger (breakpoints, stepping, variables, REPL) using `debugpy` from the `python3` on `PATH` (set `vim.g.debugpy_python` to use another interpreter that has it). The UI opens automatically when a session starts. **[nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text)** shows each variable's current value at the end of its line while stopped (changed values highlighted; `<leader>dv` toggles).
- **[venv-selector.nvim](https://github.com/linux-cultist/venv-selector.nvim)**: Pick the Python interpreter / virtualenv per project; restarts pyright and configures the debugger with it. Requires `fd`.

### Tasks, Data & Databases
- **[overseer.nvim](https://github.com/stevearc/overseer.nvim)**: Task runner with output panel. Templates: `pytest`, plus any shell command.
- **[csvview.nvim](https://github.com/hat0uma/csvview.nvim)**: CSV/TSV shown as an aligned, column-coloured table (display only). Auto-enabled for `csv`/`tsv`; `<leader>cv` overlays it on any other tab-separated file (BED, GTF, VCF, SAM).
- **[bioSyntax](https://github.com/bioSyntax/bioSyntax-vim)**: Syntax highlighting for bioinformatics formats: FASTA/FASTQ (per-base and per-residue colours), SAM, VCF, BED, GTF/GFF/GFF3, PDB, Clustal, faidx, flagstat, Nexus, CWL.
- **[vim-dadbod](https://github.com/tpope/vim-dadbod)** + **[vim-dadbod-ui](https://github.com/kristijanhusak/vim-dadbod-ui)** + completion: SQL client for Postgres, SQLite, DuckDB and more. With the DuckDB CLI installed (optional), it queries CSV/Parquet files directly, e.g. `:DB duckdb: select * from "counts.csv" where count > 100`.

### Navigation & Editing Helpers
- **[flash.nvim](https://github.com/folke/flash.nvim)**: `s` + two characters jumps to any match on screen via labels; `S` selects a treesitter node; `f`/`t` get labels too.
- **[oil.nvim](https://github.com/stevearc/oil.nvim)**: Edit a directory as a buffer (`-`): rename by editing a line, `dd` to delete, paste to move, `:w` applies.
- **[trouble.nvim](https://github.com/folke/trouble.nvim)**: Panel for diagnostics, LSP references, quickfix and TODOs.
- **[grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim)**: Project-wide find & replace with live preview (ripgrep syntax).

### Testing
- **[neotest](https://github.com/nvim-neotest/neotest)** + **[neotest-python](https://github.com/nvim-neotest/neotest-python)**: pytest runner with per-test pass/fail signs in the gutter, a summary tree, inline failure diagnostics, watch mode, and "debug nearest test" via nvim-dap. Uses the same interpreter resolution as the debugger.

### Jupyter in the editor (molten)
- **[molten-nvim](https://github.com/benlubas/molten-nvim)**: Runs code on a real Jupyter kernel with text outputs rendered below each `# %%` cell. **[jupytext.nvim](https://github.com/GCBallesteros/jupytext.nvim)** opens `.ipynb` files as percent-format Python and converts back on save; it is loaded only when `jupytext` is installed (otherwise `.ipynb` opens as JSON).
  Per project: `<leader>mK` from a file in the project registers its environment as a kernel: the activated conda env (kernel named after it, e.g. `dev`; `ipykernel` installed with `conda install` if missing) or the project venv (named after the project folder; `pip install`). By hand: install `ipykernel` in the environment, then `<env>/bin/python -m ipykernel install --user --name <name>`. Start it with `<leader>mi`.
  Note: `ipykernel` adds no `ipykernel` command; it is a module (`python -m ipykernel`). To see which kernels are registered and where they point: `jupyter kernelspec list` (`jupyter kernelspec remove <name>` deletes one).

### Terminals
- **[toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim)**: Manages terminal instances: a shell that keeps running while hidden, and lazygit.

### DevOps & Markdown
- **Syntax Plugins**: GitHub Actions workflow extras on top of the treesitter YAML parser, and Jenkinsfile syntax.
- **[render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)**: Renders headings, tables, checkboxes, code blocks and links in the buffer itself (the raw line shows while the cursor is on it; `<leader>tM` keeps it rendered). `<leader>tm` toggles.

---

## 🩺 Diagnostics & Error Messages (LSP)

Diagnostic severities (like Python errors from `pyright` or `ruff`) show as a single character (e.g., `E` for Error, `W` for Warning) in the **Sign Column** on the left side of the screen. The full message is shown inline only for the line the cursor is on (`virtual_text = { current_line = true }`), keeping the rest of the buffer uncluttered.

To read the complete, multi-line error message and easily move between errors, use the diagnostic keybindings to open a floating window at your cursor.

---

## ⌨️ Keyboard Shortcuts

This configuration maps the `<leader>` key to its default (`\`) unless explicitly overridden.

### General Utilities
| Keybinding | Action |
| --- | --- |
| `<C-h>` | Clear search highlights |
| `<Space>` | Toggle code folding (zo/zc) |
| `<C-Left>` | Move to previous word (`b`) |
| `<C-Right>` | Move to next word (`w`) |
| `<leader>F` | Format buffer or selection: `isort --profile black` + `black` for Python, `shfmt` for shell, LSP fallback otherwise |
| `<leader>?` | Show buffer-local keymaps (which-key) |
| `gcc` / `gc{motion}` / `gc` (visual) | Toggle comment on the line / motion / selection (built-in, uses the filetype's `commentstring`; `gcip` comments a paragraph, `gcgc` or `gcu` uncomments a block) |
| `<leader>ipdb` | Quickly inserts `import ipdb; ipdb.set_trace(context=10)` |
| `grn` | Rename symbol with live preview (inc-rename); `<CR>` applies, `<Esc>` cancels |
| `<leader>j` / `<leader>J` | Split ⇄ join the call / list / dict under the cursor (treesj); `J` splits nested ones recursively |
| `]r` / `[r` | Next / previous occurrence of the word under the cursor (illuminate) |
| `<leader>tm` | Toggle in-buffer markdown rendering |
| `<leader>tM` | Markdown: keep the cursor line rendered too (no raw text under the cursor), per buffer; again to show it raw for editing |
| quickfix window | `p` toggle preview, `zf` fzf-filter the list, `zn` / `zN` keep only / drop the entries marked with `<Tab>` (nvim-bqf) |

### File & Code Navigation
| Keybinding | Action |
| --- | --- |
| `<leader>nt` | Toggle file explorer tree (NvimTree). Always on the far left, full height, 35 columns, whatever you do with the other windows (`lua/config/sidebars.lua`) |
| `<leader>nf` | Reveal current file in explorer tree |
| `<leader>tb` | Toggle Code Outline (Aerial). Always on the far right, full height, 40 columns; shows the symbols of whichever window you are in |
| `{` / `}` | Jump to previous/next symbol (Aerial, LSP-driven) |
| `]f` / `[f` | Jump to next/previous function start (treesitter) |
| `]F` / `[F` | Jump to next/previous function end |
| `]k` / `[k` | Jump to next/previous class |
| `<leader>tl` | Search Workspace TODOs via Telescope |

### Fuzzy Finding (Telescope)
| Keybinding | Action |
| --- | --- |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep (Search text in files) |
| `<leader>fb` | Search open buffers |
| `<leader>fh` | Search help manuals |
| `<leader>fF` / `<leader>fG` | Find files / live grep including git-ignored and hidden files |
| `<leader>fr` | LSP references (when a server is attached) |
| `<leader>fs` / `<leader>fS` | LSP symbols in buffer / workspace |
| `<leader>fd` / `<leader>fD` | Diagnostics in buffer / workspace |

### LSP (buffer-local, when a server is attached)
| Keybinding | Action |
| --- | --- |
| `gd` | Go to definition (Telescope) |
| `gD` | Go to declaration |
| `gy` | Go to type definition |
| `K` | Hover documentation (Neovim default) |
| `grn` / `gra` / `grr` / `gri` / `gO` | Rename / code action / references / implementation / outline (Neovim 0.11 defaults) |

### Git Hunks (gitsigns)
Each `<leader>h` key also works as `<leader>g` with the same letter (`<leader>gp` = `<leader>hp`), except the index diff, which is `<leader>gi` because `<leader>gd` is Diffview.

| Keybinding | Action |
| --- | --- |
| `]c` / `[c`, `<leader>gj` / `<leader>gk` | Next / previous hunk |
| `<leader>hs` / `<leader>hr` | Stage / reset hunk (also in visual mode) |
| `<leader>hS` / `<leader>hR` | Stage / reset whole buffer |
| `<leader>hu` | Undo stage hunk |
| `<leader>hp` | Preview hunk |
| `<leader>hb` | Blame current line |
| `<leader>hB` | Toggle inline blame |
| `<leader>hd` (`<leader>gi`) | Diff buffer against index |
| `ih` | Text object: hunk under cursor |

### Terminals
| Keybinding | Action |
| --- | --- |
| `<M-\>` (Alt-\) | Toggle the toggleterm shell (bottom split). Works from normal, insert and terminal mode; the shell keeps running while hidden. In a terminal it hides that one (also a floating one). `2<M-\>` = second shell, `:ToggleTerm direction=float` / `vertical` for other layouts. On macOS, iTerm2 needs Option set to "Esc+" for Alt keys |
| `<leader>tT` | Same toggle from normal mode |
| `<leader>tF` | Toggle a separate shell in a floating window |
| `<leader>tv` | Open standard terminal in a vertical split |
| `<leader>th` | Open standard terminal in a horizontal split |
| `<Esc><Esc>` or `<C-\><C-n>` | (terminal mode) Go to normal mode, to scroll, select and copy the output (`v`, `y`); `i` goes back to typing. A single `<Esc>` still reaches the program |

### Tabs
| Keybinding | Action |
| --- | --- |
| `<leader>Tn` / `<leader>Tp` | Next / previous tab (built in: `gt` / `gT`) |
| `<leader>T1` … `<leader>T9` | Go to tab 1–9 |
| `<leader>Tb` | Back to the last used tab |
| `<leader>Tt` / `<leader>Tc` / `<leader>To` | New tab / close tab / close the other tabs |
| `<leader>T>` / `<leader>T<` | Move the tab right / left |
| `<C-t>` | (nvim-tree, Telescope) open the selected file in a new tab |
### Jupyter cells (molten)
| Keybinding | Action |
| --- | --- |
| `<leader>mi` | Start a kernel (prompts for the kernelspec name). Refuses if the buffer already has one: each `:MoltenInit` *adds* a kernel, and with two attached every cell run asks "Please select a kernel" |
| `<leader>mD` | Shut down the kernel(s) attached to this buffer (`:MoltenDeinit`); use it if you end up with two and get asked to pick one on every run. `:MoltenInfo` shows what is attached |
| `<leader>mK` | Register the project environment as a Jupyter kernel (`ipykernel install --user --name <name>`; default name = the conda env's name, or the project folder for a venv; installs `ipykernel` if missing, with conda or pip), then offers to start it |
| `<leader>mc` | Run the `# %%` cell under the cursor |
| `<leader>mj` | Run cell and move to the next (Jupyter Shift-Enter) |
| `<leader>ml` / `<leader>mv` / `<leader>me` | Run line / visual selection / motion |
| `<leader>mr` / `<leader>ma` | Re-run cell under cursor / all cells |
| `]%` / `[%` | Next / previous cell |
| `<leader>mo` | Enter the output window: a normal buffer, so `y`, `V`, `/` etc. work; `q` leaves. Scrolls first if the cell is at the bottom of the window (molten cannot open the float there and would error) |
| `<leader>ms` / `<leader>mh` / `<leader>md` | Show / hide / delete the output |
| `<leader>mb` | Open the cell's HTML output in the browser (works from the code or output window; silently does nothing if the cell has no such output) |
| `<leader>mx` / `<leader>mR` | Interrupt / restart kernel |
| `<leader>mI` | Kernel info |

### Tasks (overseer)
| Keybinding | Action |
| --- | --- |
| `<leader>or` | Run a task from the template picker (pytest, ...) |
| `<leader>oc` | Run an arbitrary shell command as a task |
| `<leader>ot` | Toggle the task panel (output, status; `?` for actions) |
| `<leader>oa` | Choose an action for a task (restart, open output, dispose...) |
| `<leader>oq` | Quick action on the most recent task |
| `<leader>ol` | Re-run the last task |

**VS Code tasks and launch configs.** Tasks from `.vscode/tasks.json` in the current directory show up in `<leader>or` by their label, and configurations from `.vscode/launch.json` in the debugger's `<F5>` list (a `preLaunchTask` runs through overseer first). `inputs` of type `promptString` become a prompt and `pickString` a picker, asked every time like in VS Code (default first / prefilled; `<Esc>` cancels the task); `${workspaceFolder}`, `${file}`, `${env:VAR}` and `dependsOn` work. Inputs of type `command` that run a shell command through the Tasks Shell Input extension (`"command": "shellCommand.execute"`, the command in `args.command`) are run by this config (`lua/config/vscode_inputs.lua`): one line of output is used as is (also with `useFirstResult`), several open a picker. In `launch.json` they run when the debugger connects, after the `preLaunchTask`, so e.g. a debug port read with `docker ps` from the container that task started is found. Other `command` inputs (other extensions) and `${command:...}` variables are not supported.

### Git (fugitive)
Everything starts from `:G`. Typical commit: `:G`, `=` on each file to review it, `s` what you want, `cc`, write the message, `:wq`.

| Keybinding | Action |
| --- | --- |
| `<leader>gg` | Status window (`:G`, keys below) |
| `<leader>ga` / `<leader>gA` | Add (stage) the current file / all changes, new files included |
| `<leader>gx` | Unstage the current file |
| `<leader>gc` / `<leader>gC` | Commit / amend the last commit: write the message, `:wq` (an empty message aborts) |
| `<leader>gP` / `<leader>gU` | Push / pull. Push always goes to the remote branch with the same name as yours (`git push origin HEAD`), whatever your branch tracks: a branch made with `git checkout --track origin/main -b my_branch` goes to `origin/my_branch`, never `main`, and keeps pulling from `main`. On `main` / `master` it asks first |
| `<leader>gI` | Interactive rebase of the last N commits (`git rebase -i HEAD~N`): `5<leader>gI` for 5, without a count it asks. The todo list opens in a window: change `pick` to `reword` / `edit` / `squash` / `fixup` / `drop`, reorder lines, `:wq` to start (empty it to cancel). On a conflict, `<leader>gM`; `:G rebase --continue` / `--abort` |
| `<leader>go` | Switch branch (Telescope; `<C-a>` in it creates a branch from what you typed) |

| In the `:G` status window | Action |
| --- | --- |
| `s` / `u` / `-` | Stage / unstage / toggle the file, hunk, or selected lines (visual mode) under the cursor |
| `=` | Expand / collapse the inline diff of the file (then `s` / `u` work per hunk) |
| `<Enter>` / `dv` | Open the file / side-by-side diff of it |
| `X` | Discard the change (no undo) |
| `cc` / `ca` / `ce` | Commit / amend (edit message) / amend (keep message). An empty message aborts |
| `czz` / `czp` | Stash / pop the stash |
| `g?` / `gq` | All keys / close the window |

| Command | Action |
| --- | --- |
| `:G <args>` | Any git command: `:G push`, `:G pull --rebase`, `:G switch -c feature`, `:G log --oneline` |
| `:G blame` | Blame column. `<Enter>` on a line opens the commit, `~` re-blames from its parent, `gq` closes |
| `:Gvdiffsplit [rev]` | Current file vs. the index (or `rev`, e.g. `HEAD~2`) side by side |
| `:Gclog` | The current file's commits in the quickfix list (`]q` / `[q` to step through) |
| `:Gread` / `:Gwrite` | Replace the buffer with the index version (undo with `u`) / stage the whole file |
| `:GMove <name>` / `:GDelete` | `git mv` / `git rm`, keeping the buffer in sync |
| `:GBrowse` | Open the file (or the selected lines) on GitHub (vim-rhubarb) |
| `:Gvdiffsplit!` | In a conflicted file: three-way view, yours (`//2`) left, theirs (`//3`) right. In the middle, `:diffget //2` or `:diffget //3` takes that side for the hunk; save, then `s` in `:G` marks it resolved |

For single hunks while editing, gitsigns is quicker (see Git Hunks); for reviewing a whole change set or a file's history, diffview (below).

**Submodules.** Fugitive (and gitsigns) work on the repository of the current file, so inside a submodule that is the submodule:

| Where you run `:G` | Status shown | `s` on an entry stages |
| --- | --- | --- |
| A file inside the submodule | The submodule's own status | The file change, in the submodule's repository |
| A file in the main project | The main project's; the submodule is one line (`M libs/foo`: new commits or modified content) | The submodule's commit pointer in the main project, not its files |

Usual flow: open a file in the submodule, `:G`, stage and `cc` there, `:G push`; then open a file in the main project, `:G`, `s` on the submodule line (the new pointer) and `cc`. `=` on the submodule line in the main project shows only the pointer change (`Subproject commit abc… → def…`); for the file diff, use the submodule's own `:G`. `:cd` into the submodule to point diffview and the other git tools at it whichever file is open; `:cd -` goes back to the previous directory (`:cd ..` to the parent, `:pwd` shows where you are). `:lcd path/to/submodule` changes it for the current window only (other windows stay in the main project; `:lcd -` undoes it).

### Git (diffview / lazygit)
| Keybinding | Action |
| --- | --- |
| `<leader>gd` | Diff working tree against index/HEAD |
| `<leader>gD` | Diff against a revision you type (e.g. `HEAD~3`, a branch) |
| `<leader>gf` | Diff of the current file only (its uncommitted changes, side by side) |
| `<leader>gh` | History of the current file (visual: of the selected lines) |
| `<leader>gH` | History of the branch |
| `<leader>gm` | Diff this branch against `origin/main` |
| `<leader>gq` | Close diffview |
| `<leader>gl` | lazygit (floating; only when `lazygit` is installed) |

**Conflicts** (`<leader>gM`), after a merge, rebase, cherry-pick or a stash pop/apply that conflicted. Opens Diffview's merge tool, one conflicted file at a time:

```
+--------------+---------------+--------------+
|              |  OURS         |  THEIRS      |
|  file list   +---------------+--------------+
|  (left)      |  the merged file (saved)     |
+--------------+------------------------------+
```

A message says what was interrupted and what to run when you are done. "Ours" and "theirs" depend on the operation: in a merge or a stash pop, ours is your current branch and theirs is the branch / the stash; in a rebase it is the other way round (ours = the branch you rebase onto, theirs = your own commit). The window bars show which commit each side is.

| Key (in the merge tool) | Action |
| --- | --- |
| `]x` / `[x` | Next / previous conflict |
| `<leader>co` / `<leader>ct` / `<leader>cb` / `<leader>ca` | Take ours / theirs / base / all of them for this conflict |
| `<leader>cO` / `<leader>cT` / `<leader>cB` / `<leader>cA` | Same for every conflict in the file |
| `dx` | Delete the conflict (keep none) |
| `:w`, then `-` on the file in the file list | Save and stage it as resolved |
| `<leader>b` / `<leader>gq` | Hide the file list / close the view |

Or edit the merged file by hand. Then: rebase `:G rebase --continue`; merge `<leader>gc`; cherry-pick `:G cherry-pick --continue`; stash, nothing (the stash is kept, `<leader>gzd` drops it). `:G rebase --abort` / `:G merge --abort` give up.

**Stash** (`<leader>gz`), in the repository of the current file. Stashing saves your open files first.

| Keybinding | Action |
| --- | --- |
| `<leader>gzz` | Stash changes; asks for a message (empty = git's "WIP on <branch>") |
| `<leader>gzu` | Same, including untracked (new) files |
| `<leader>gzs` | Stash only the staged changes (git 2.35+) |
| `<leader>gzp` | Pop the latest stash (apply and remove it) |
| `<leader>gza` | Apply the latest stash, keeping it |
| `<leader>gzd` | Drop the latest stash (asks first) |
| `<leader>gzl` | List stashes in Telescope with a diff preview; Enter applies the selected one |
| `<leader>gzv` | Browse stashes in Diffview (every file of each stash) |

### Data & Databases
| Keybinding | Action |
| --- | --- |
| `<leader>cv` | Toggle CSV/TSV table view (auto-on for csv/tsv). Inside: `Tab`/`S-Tab` next/prev field, `Enter`/`S-Enter` next/prev row, `if`/`af` field text objects |
| `<leader>Dt` | Toggle the database UI (connections, tables, saved queries) |
| `<leader>Da` | Add a connection (e.g. `duckdb:///path/db.duckdb`, `duckdb:` for in-memory, `postgresql://...`) |
| `<leader>Df` | Find the DB buffer for the current file |
| `:DQR [host] <sql>` | Same query, but run by the **remote** `duckdb` over SSH, nothing transferred. In an `scp://` / `oil-ssh://` buffer the host and `%` come from the buffer; otherwise give the host first (omit it to reuse the last one). Result in a scratch split, `q` closes. Needs `duckdb` on the server (`curl -L https://install.duckdb.org \| sh`), not locally. |
| `:DB <url> <sql>` | Run a one-off query, result in a split (`%` is **not** expanded here) |
| `:DQ <sql>` | SQL query on the current CSV/TSV file (with the `duckdb` CLI: DuckDB, also Parquet; without it: Python's built-in SQLite, numeric columns typed as numbers, result in a split, `q` closes). A missing header row is detected (columns are then `column0`, `column1`, …); `:DQ!` forces "no header": `%` = the file, and if there is no `FROM` the file is used as the source. Remote (`scp://`, `oil-ssh://`), unnamed or unsaved buffers are queried from a temp copy of their contents. `:DQ select a from % where score > 0.799`, `:DQ select a where score > 0.799`, `:DQ select count(*)` |

### Navigation (flash / oil / trouble / grug-far)
| Keybinding | Action |
| --- | --- |
| `s` + 2 chars | Flash jump to any on-screen match (labels); works as a motion after `d`, `y`, `c` |
| `S` | Flash: select a treesitter node (repeat to grow) |
| `r` (after an operator) | Remote: operate on a flash target elsewhere, cursor returns |
| `-` / `<leader>-` | Oil: parent directory as an editable buffer (split / float). `q` closes, `:w` applies edits |
| `<leader>xx` / `<leader>xX` | Trouble: workspace / buffer diagnostics |
| `<leader>xs` / `<leader>xl` | Trouble: symbols / LSP references & definitions |
| `<leader>xq` / `<leader>xL` / `<leader>xt` | Trouble: quickfix / location list / TODOs |
| `<leader>sr` | Search & replace across the project (visual: with selection prefilled) |
| `<leader>sw` | Search & replace the word under the cursor |
| `<leader>sf` | Search & replace within the current file |

### Remote files (SSH)
| Command | Action |
| --- | --- |
| `:e scp://user@host//abs/path/file.csv` | Open a remote file through netrw (copied over; `:w` copies back). **Two slashes** after the host for an absolute path; one slash means relative to the remote home: `scp://user@host/campaigns/file.csv` |
| `:e oil-ssh://user@host//abs/path/` | Browse a remote directory with oil. Same rule: `//abs/path/` or `/relative/to/home/`. Enter opens a file, `-` goes up, `q` closes |
| `:DQ` / `:DQR` | Query the remote CSV/TSV from either buffer type (see Data & Databases) |

`ssh://` URLs are not understood by Neovim. Key-based login is required (no password prompts); hosts from `~/.ssh/config` work. With a wrong/relative path oil shows an empty listing (its fallback uses bash syntax that Ubuntu's `/bin/sh` rejects), so check the slashes first.

### Tests (neotest)
| Keybinding | Action |
| --- | --- |
| `<leader>tt` | Run nearest test |
| `<leader>tf` | Run current file |
| `<leader>ta` | Run all tests under the cwd |
| `<leader>tr` | Re-run last |
| `<leader>td` | Debug nearest test (nvim-dap) |
| `<leader>tx` | Stop running tests |
| `<leader>ts` | Toggle summary tree (sidebar). Inside: `Enter` jump to test, `Tab` expand/collapse, `r` run, `d` debug, `o` output, `u` stop, `w` watch, `m`/`R` mark/run marked, `?` help |
| `<leader>to` | Show output of the test under the cursor (floating) |
| `<leader>tO` | Toggle the output panel |
| `<leader>tw` | Watch current file: re-run on every save |
| `]t` / `[t` | Jump to next / previous failed test |

### Python Debugging (nvim-dap)
| Keybinding | Action |
| --- | --- |
| `<F5>` / `<leader>dc` | Start / continue (pdb `c`) |
| `<leader>dn` | Next line, step over (pdb `n`) |
| `<leader>ds` | Step into (pdb `s`) |
| `<leader>do` | Step out, return (pdb `r`) |
| `<leader>dk` / `<leader>dj` | Move up / down the call stack (pdb `u` / `d`) |
| `<leader>dh` | Run to cursor (pdb `until`) |
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Conditional breakpoint |
| `<leader>dr` | Jump to the debug REPL pane (opens one if not visible). Accepts pdb commands: `n`, `s`, `r`, `c`, `u`, `d`, `w`/`bt`, `a`/`locals`, `until`, `q`, `h`. Anything else is evaluated as Python in the current frame. |
| `<leader>du` | Toggle debug UI (opens automatically on session start and stays open so output is readable) |
| `<leader>dK` | Evaluate the expression under the cursor / selection in a float, with the cursor in it: `j`/`k` move, `<CR>` expands or collapses a member, `e` edits the value, `q` closes |
| `<leader>dl` | Re-run last session |
| `<leader>dq` | Terminate session and close the UI |
| `<leader>dm` / `<leader>df` | Debug nearest pytest method / class |
| `<leader>dv` | Toggle inline variable values (nvim-dap-virtual-text) |
| `<leader>vs` | Select Python virtualenv |

### Completion & Snippets (insert mode)
| Keybinding | Action |
| --- | --- |
| `<C-Space>` | Trigger completion |
| `<CR>` | Confirm |
| `<Tab>` / `<S-Tab>` | Next / previous item; outside the menu, expand snippet or jump between placeholders |
| `<C-f>` / `<C-b>` | Scroll documentation |

### Visual Mode
| Keybinding | Action |
| --- | --- |
| `<` / `>` | Indent block left/right and keep it selected |

### Text Objects (treesitter)
Whole functions, classes and arguments as text objects: they work after any operator (`d` delete, `y` yank, `c` change, `v` select, `gc` comment), wherever the cursor is inside them. `a` = around (the whole thing), `i` = inside (only the contents). They need the language's treesitter parser.

| Object | Covers |
| --- | --- |
| `af` / `if` | The whole function / only its body |
| `ac` / `ic` | The whole class / only its body |
| `aa` / `ia` | An argument with its comma / only the argument |

Examples: `vaf` selects the function, `yaf` copies it, `daf` deletes it, `cif` replaces its body, `gcaf` comments it out; `dia` on `b` in `f(a, b, c)` deletes just `b`, `daa` also its comma.

| Motion | Jump to |
| --- | --- |
| `]f` / `[f` | Next / previous function start |
| `]F` / `[F` | Next / previous function end |
| `]k` / `[k` | Next / previous class |

### Diagnostic / Error Navigation
| Keybinding | Action |
| --- | --- |
| `gl` / `<leader>e` | Open floating window showing the full diagnostic error message |
| `[d` | Jump cursor to the previous error |
| `]d` | Jump cursor to the next error |

---

## 🐍 The Python provider

Neovim's Python provider (`pynvim`) runs molten (and jupytext.nvim). `lua/config/options.lua` picks the interpreter in this order:

1. `~/.local/share/nvim/venv/bin/python3`, a venv only for Neovim, if it exists;
2. the environment activated before starting Neovim: `$VIRTUAL_ENV`, or a conda environment other than `base` (`$CONDA_PREFIX`). With the tools from `environment.yml` installed into your conda environment, it has `pynvim`, `jupyter_client` and `nbformat`;
3. `python3` on `PATH`.

After the first install, or after molten updates, run `:UpdateRemotePlugins` once with a Python buffer open.
