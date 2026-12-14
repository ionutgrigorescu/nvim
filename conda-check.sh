#!/usr/bin/env bash
# Check environment.yml against this machine before `conda env update`.
# Each package is one of:
#   system   its command is already on PATH (machine-wide, or already in the
#            active env); left out
#   conda    the configured conda channels have it; kept
#   MISSING  neither; left out
# The Python modules (pynvim, jupyter_client, nbformat, debugpy) are always
# checked with conda, since they must be in the env's own Python.
# Writes <file>.trimmed.yml next to the input, which then always resolves:
#   bash conda-check.sh [environment.yml]
#   conda env update -n dev -f environment.trimmed.yml
# Run it with your work environment (e.g. dev) active.
set -u
src=${1:-environment.yml}
out=${src%.yml}.trimmed.yml

command -v conda >/dev/null || { echo "conda not found on PATH" >&2; exit 1; }

cmd_for() { # conda package -> command it provides ("" = Python module)
  case $1 in
    ripgrep) echo rg ;;
    fd-find) echo fd ;;
    nodejs) echo node ;;
    go-shfmt) echo shfmt ;;
    c-compiler) echo cc ;;
    cxx-compiler) echo c++ ;;
    pyright) echo pyright-langserver ;;
    python-lsp-server) echo pylsp ;;
    postgresql) echo psql ;;
    sqlite) echo sqlite3 ;;
    python) echo python3 ;;
    tree-sitter-cli) echo tree-sitter ;;
    duckdb-cli) echo duckdb ;;
    pynvim | jupyter_client | nbformat | debugpy) echo "" ;;
    *) echo "$1" ;;
  esac
}

sed -n '1,/^dependencies:/p' "$src" >"$out"
grep -E '^  - [A-Za-z]' "$src" | sed -E 's/^  - ([^ #]+).*/\1/' | while read -r spec; do
  pkg=${spec%%[<>=]*}
  cmd=$(cmd_for "$pkg")
  if [ -n "$cmd" ] && command -v "$cmd" >/dev/null; then
    printf '%-22s system  %s\n' "$pkg" "$(command -v "$cmd")"
  elif conda search -q "$spec" >/dev/null 2>&1; then
    printf '%-22s conda\n' "$pkg"
    echo "  - $spec" >>"$out"
  else
    printf '%-22s MISSING\n' "$pkg"
  fi
done
echo "Wrote $out. Install with: conda env update -n <your env> -f $out"
