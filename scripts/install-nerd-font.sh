#!/usr/bin/env bash
# Install a Nerd Font for the current user (no root), for the icons in the
# file tree, status line, Telescope and the database UI. macOS, Fedora,
# Ubuntu and Debian; works on any Linux with fontconfig.
#
#   bash scripts/install-nerd-font.sh                 # JetBrainsMono
#   bash scripts/install-nerd-font.sh FiraCode        # another font
#   NERD_FONT_VERSION=v3.4.0 bash scripts/install-nerd-font.sh
#
# Font names are the release asset names on
# https://github.com/ryanoasis/nerd-fonts/releases (JetBrainsMono, FiraCode,
# Hack, Meslo, SourceCodePro, UbuntuMono, DejaVuSansMono, ...).
#
# The font is drawn by the terminal you look at, not by the machine Neovim
# runs on. Over SSH, install it on your own computer. On WSL with Windows
# Terminal, install it in Windows (download the .zip, select the .ttf files,
# right click > Install), then pick it in Settings > Profile > Appearance.
set -euo pipefail

font=${1:-JetBrainsMono}
version=${NERD_FONT_VERSION:-latest}

if [ "$version" = latest ]; then
  url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$font.tar.xz"
else
  url="https://github.com/ryanoasis/nerd-fonts/releases/download/$version/$font.tar.xz"
fi

missing=()
command -v curl >/dev/null || missing+=(curl)

if [ "$(uname -s)" = Darwin ]; then
  # macOS: per-user fonts, picked up without a cache refresh. The system tar
  # reads .tar.xz.
  os=mac
  dest=$HOME/Library/Fonts/NerdFonts/$font
  pm="brew install"
else
  os=linux
  dest=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/NerdFonts/$font
  # Package names and installer of this distribution.
  . /etc/os-release 2>/dev/null || true
  case " ${ID:-} ${ID_LIKE:-} " in
    *" fedora "* | *" rhel "*) pm="sudo dnf install"; xz_pkg=xz ;;
    *" debian "* | *" ubuntu "*) pm="sudo apt install"; xz_pkg=xz-utils ;;
    *) pm="your package manager:"; xz_pkg=xz ;;
  esac
  command -v xz >/dev/null || missing+=("$xz_pkg")
  command -v fc-cache >/dev/null || missing+=(fontconfig)
  if grep -qi microsoft /proc/version 2>/dev/null; then
    echo "Note: this is WSL. Windows Terminal uses Windows fonts, so this only"
    echo "helps Linux GUI apps (WSLg). See the top of this script."
  fi
fi

if [ ${#missing[@]} -gt 0 ]; then
  echo "Missing: ${missing[*]}" >&2
  echo "Install them with $pm ${missing[*]}" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $font ($version)..."
if ! curl -fL --retry 3 -o "$tmp/$font.tar.xz" "$url"; then
  echo "Download failed: $url" >&2
  echo "Check the font name against the release assets." >&2
  exit 1
fi

rm -rf "$dest"
mkdir -p "$dest"
tar -xf "$tmp/$font.tar.xz" -C "$dest"

echo "Installed in $dest"
echo "Font families now available:"
if [ "$os" = linux ]; then
  fc-cache -f "$dest" >/dev/null
  fc-list : family | cut -d, -f1 | grep -i "nerd font" | grep -i "${font:0:6}" | sort -u | sed "s/^/  /"
  cat <<'EOF'

Select one of them (a "Mono" one fits a terminal best) in your terminal:
  GNOME Terminal: Preferences > your profile > Custom font
  Ptyxis (Fedora, Ubuntu 25.10+): Preferences > Appearance > Font
  kitty: font_family in ~/.config/kitty/kitty.conf
Then restart Neovim.
EOF
else
  # File names without style and extension, e.g. JetBrainsMonoNerdFontMono.
  for f in "$dest"/*.[ot]tf; do
    b=${f##*/}
    echo "  ${b%%-*}"
  done | sort -u
  cat <<'EOF'

Select one of them (a "Mono" one fits a terminal best; the menus show it with
spaces, e.g. "JetBrainsMono Nerd Font Mono") in your terminal:
  Terminal: Settings > Profiles > Text > Font > Change
  iTerm2: Settings > Profiles > Text > Font
  kitty: font_family in ~/.config/kitty/kitty.conf
Then restart Neovim.
EOF
fi
