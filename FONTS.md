# Fonts

The file tree, status line, Telescope, which-key and the database UI use icons from a **Nerd Font**: a programming font with thousands of icons added. Without one, the editor works the same, but some icons show as boxes or question marks.

## Where to install it

The font is drawn by the **terminal you look at**, not by the machine Neovim runs on. Install it where the terminal window is:

| You work in | Install the font on |
|---|---|
| A terminal on your Linux or Mac desktop, Neovim local | that desktop |
| A terminal on your desktop, `ssh` to a server, Neovim there | your desktop, **not** the server |
| Windows Terminal → WSL (→ tmux → ssh) → Neovim | **Windows**, not WSL or the server |

tmux, ssh and WSL just pass the characters through; they need nothing.

Any Nerd Font works. These steps use **JetBrains Mono**; others are on the [releases page](https://github.com/ryanoasis/nerd-fonts/releases) (FiraCode, Hack, Meslo, SourceCodePro, UbuntuMono, DejaVuSansMono, ...). Each comes in three variants: pick **"... Nerd Font Mono"** for a terminal (every icon one cell wide), not "Propo". The "NL" fonts are the same without ligatures.

## Windows (Windows Terminal, also with WSL)

1. Download `JetBrainsMono.zip` from the [latest release](https://github.com/ryanoasis/nerd-fonts/releases/latest) (under *Assets*).
2. Unzip it, select the `.ttf` files, right-click › **Install**. Plain *Install* is per user and needs no admin rights; *Install for all users* needs admin.
3. Windows Terminal › Settings › your profile (e.g. the WSL one) › Appearance › Font face: **JetBrainsMono Nerd Font Mono** › Save.

With [Scoop](https://scoop.sh) instead: `scoop bucket add nerd-fonts` then `scoop install JetBrainsMono-NF-Mono`.

## macOS

With the script in this repository (installs to `~/Library/Fonts`, needs only `curl`):

```bash
bash scripts/install-nerd-font.sh             # JetBrainsMono
bash scripts/install-nerd-font.sh FiraCode    # or another one
```

Or with Homebrew: `brew install --cask font-jetbrains-mono-nerd-font`.

Or by hand: download `JetBrainsMono.zip` from the releases page, unzip, select the `.ttf` files and open them (Font Book › Install).

Then select **JetBrainsMono Nerd Font Mono** in the terminal:

- Terminal: Settings › Profiles › Text › Font › Change
- iTerm2: Settings › Profiles › Text › Font
- kitty: `font_family JetBrainsMono Nerd Font Mono` in `~/.config/kitty/kitty.conf`
- WezTerm: `config.font = wezterm.font("JetBrainsMono Nerd Font Mono")` in `~/.wezterm.lua`

## Linux: Fedora, Ubuntu, Debian (and others)

With the script (installs to `~/.local/share/fonts`, no root):

```bash
bash scripts/install-nerd-font.sh
```

It needs `curl`, `xz` and `fontconfig`, and says how to install whichever is missing:

```bash
sudo dnf install curl xz fontconfig          # Fedora
sudo apt install curl xz-utils fontconfig    # Ubuntu, Debian
```

Or by hand:

```bash
mkdir -p ~/.local/share/fonts/NerdFonts/JetBrainsMono
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
tar -xf JetBrainsMono.tar.xz -C ~/.local/share/fonts/NerdFonts/JetBrainsMono
fc-cache -f
fc-list | grep -i "JetBrainsMono Nerd"       # check
```

Then select **JetBrainsMono Nerd Font Mono** in the terminal:

- Ptyxis (Fedora, Ubuntu 25.10+): Preferences › Appearance › Font (turn off "Use System Font")
- GNOME Terminal: Preferences › your profile › Text › Custom font
- Konsole: Settings › Edit Current Profile › Appearance › Font
- kitty: `font_family JetBrainsMono Nerd Font Mono` in `~/.config/kitty/kitty.conf`
- Alacritty: `[font.normal] family = "JetBrainsMono Nerd Font Mono"` in `~/.config/alacritty/alacritty.toml`

Fedora also packages some Nerd Fonts system-wide; `dnf search nerd-fonts` lists them.

## Check

Restart the terminal (some read fonts only at start), then in Neovim open the file tree (`<leader>nt`): files should show language icons, folders a folder icon. Or print a few icons in the shell:

```bash
printf '   \n'     # vim, folder, python, github
```

Boxes or question marks mean the terminal isn't using the Nerd Font (check the profile you actually opened) or, over SSH, that the font was installed on the server instead of your machine.
