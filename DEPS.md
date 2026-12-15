# Dependencies

Everything outside Neovim comes from conda, in [`environment.yml`](environment.yml). Install it into the conda environment you work in (here `dev`), so one environment holds both the editor tools and your project's packages:

```bash
conda env update -n dev -f environment.yml
conda activate dev
nvim
```

Start Neovim from a shell where that environment is active. The language servers, formatters and the Python provider are found on `PATH`, and pyright, the debugger, neotest and molten use the activated environment (`$CONDA_PREFIX`; `base` is ignored) for your project's packages. Without a conda environment of your own, `conda env create -f environment.yml` makes one called `nvim`.

Use one environment rather than a separate one for the editor: only one conda environment is fully active at a time, so with two, either the language servers or your packages would be missing from `PATH`.

To check what your conda channels offer without installing anything:

```bash
conda env create -n nvim-check -f environment.yml --dry-run
```

`environment.yml` lists no channels, so conda uses the ones configured on your machine (`conda config --show channels`): conda-forge, Anaconda's defaults or an in-house mirror. The package names are conda-forge's. Your channels may lack some packages, and some tools (git, tig, ...) may already be installed machine-wide. `conda-check.sh` sorts every package in the file into `system` (its command is already on `PATH`), `conda` (your channels have it) or `MISSING`, and writes `environment.trimmed.yml` with only the `conda` ones, so the update can't fail on a missing package:

```bash
conda activate dev
bash conda-check.sh
conda env update -n dev -f environment.trimmed.yml
```

Most tools are optional, see below. On conda-forge, add `-c conda-forge` to the commands.

## Required

| Package | Used by |
|---|---|
| Neovim >= 0.12 | the editor: conda's `nvim` package if your channels have 0.12 or later (commented out in `environment.yml`; conda's `neovim` package is the Python client, not the editor), else the official release from https://github.com/neovim/neovim/releases, unpacked anywhere with its `bin/` on `PATH` (no root needed) |
| `git` | lazy.nvim, fugitive, gitsigns, diffview |
| `ripgrep` | Telescope live grep, grug-far, todo-comments |
| `nodejs` | pyright and bash-language-server run on Node |
| `c-compiler`, `cxx-compiler`, `make` | telescope-fzf-native (built by lazy.nvim on install), treesitter parsers |
| `curl`, `tar`, `unzip`, `gzip` | downloads |
| `python`, `pynvim`, `jupyter_client`, `nbformat` | Python provider and molten |

## Recommended

The editor starts without these; the feature that needs one stays off.

| Package | Without it |
|---|---|
| `pyright`, `ruff` | no Python language server (completion, go to definition, diagnostics). Without pyright, `python-lsp-server` (pylsp, in Anaconda's defaults) is used if installed: completion, go to definition, hover, rename, but no type checking; ruff still lints |
| `bash-language-server`, `shellcheck` | no shell language server / shellcheck diagnostics |
| `black`, `isort`, `go-shfmt` | `<leader>F` falls back to the language server |
| `debugpy` | no debugger (nvim-dap) |
| `fzf` | no `zf` filtering in the quickfix window |
| `tig` | no `:Tig*` commands |
| `sqlite`, `postgresql` | no SQLite / Postgres connections in vim-dadbod |

## Optional

Each one is commented out in `environment.yml`; uncomment the ones your channels have.

| Package | Adds |
|---|---|
| `tree-sitter-cli` | builds treesitter parsers for Python, YAML, Bash, JSON, TOML, SQL, ... (highlighting, folding, `af`/`ic` text objects, the outline). Without it the config compiles them with the C compiler instead (`scripts/ts-shim/tree-sitter`), so the CLI is only needed for grammars that must be generated first (none of the default ones) |
| `fd-find` | venv-selector (`<leader>vs`). Telescope's file finder uses `rg` without it |
| `lazygit` | `<leader>gl` |
| `duckdb-cli` | DuckDB for `:DQ` (Parquet, DuckDB SQL; without it `:DQ` uses Python's built-in SQLite on CSV/TSV), and `duckdb:` connections in vim-dadbod. `:DQR` runs DuckDB on the server instead, so it needs it there, not here |
| `jupytext` | opens `.ipynb` notebooks as percent-format Python (jupytext.nvim); without it they open as JSON |

## Per project

In the environment you work in (`dev`, or a project venv):

| Package | Used by |
|---|---|
| `pytest` | neotest, the overseer `pytest` task |
| `ipykernel` | molten kernels: `<leader>mK` from Neovim installs it if missing (`conda install` in a conda env) and registers the kernel; by hand `python -m ipykernel install --user --name <name>` |

## Not from conda

- **Clipboard over SSH**: yanks go to your local clipboard through OSC 52, so nothing is installed on the server. The terminal must support OSC 52: Windows Terminal, kitty, WezTerm, Ghostty, foot, Alacritty, iTerm2 ("Applications in terminal may access clipboard"). GNOME Terminal and other VTE-based terminals (e.g. Sakura) don't. Under tmux, add to `~/.tmux.conf`: `set -s set-clipboard on` and `set -as terminal-features ',*:clipboard'`. Paste from your machine with the terminal's paste key.
- **Clipboard on a local Linux desktop**: `wl-clipboard` (Wayland) or `xclip` (X11), from the OS.
- **A Nerd Font** in your terminal, for the icons (file tree, status line, database UI). Without one, some icons show as boxes. The font is drawn by the terminal you look at, so over SSH install it on your own computer, not on the server. On macOS, Fedora, Ubuntu or Debian (or any Linux with fontconfig), `bash scripts/install-nerd-font.sh [FontName]` installs one for your user, under `~/Library/Fonts` on macOS and `~/.local/share/fonts` on Linux (default `JetBrainsMono`; needs `curl`, and on Linux `xz` (`xz-utils` on Debian/Ubuntu) and `fontconfig`), then pick e.g. "JetBrainsMono Nerd Font Mono" in the terminal's settings. For Windows Terminal (also with WSL), download the font's `.zip` from https://github.com/ryanoasis/nerd-fonts/releases, install the `.ttf` files in Windows and select it under Settings > Profile > Appearance.

## Check

```bash
for t in nvim git rg fd fzf node cc make python3 pyright-langserver ruff \
         bash-language-server shellcheck shfmt black isort tig sqlite3 psql \
         tree-sitter lazygit duckdb jupytext; do
  printf '%-22s %s\n' "$t" "$(command -v "$t" || echo missing)"
done
python3 -c 'import pynvim, jupyter_client, nbformat, debugpy; print("python packages OK")'
nvim --version | head -1    # must be 0.12 or later
```

Inside Neovim: `:checkhealth` and `:Lazy`.
