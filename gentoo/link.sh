#!/usr/bin/env bash
# Step 2, as your user: link the configs. Files in the way go to ~/.dotfiles-backup/<date>/.
#   ./link.sh --dry-run   show what would be linked
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; dot="$(dirname "$here")"
[ "$(id -u)" != 0 ] || { echo "run this as your user, not root" >&2; exit 1; }
dry=0; [ "${1:-}" = --dry-run ] && dry=1
backup="$HOME/.dotfiles-backup/$(date +%Y-%m-%d_%H-%M-%S)"

link() {   # source, destination under ~
  local src="$1" dest="$HOME/$2"
  [ -e "$src" ] || { echo "missing: $src" >&2; exit 1; }
  [ "$(readlink -f "$dest" 2>/dev/null)" = "$src" ] && return
  echo "~/$2"
  [ "$dry" = 1 ] && return
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$backup/$(dirname "$2")"; mv "$dest" "$backup/$2"
  fi
  ln -s "$src" "$dest"
}

# trimmed for Gentoo
link "$here/config/hypr/hyprland.lua"    .config/hypr/hyprland.lua
link "$here/config/waybar/config.jsonc"  .config/waybar/config.jsonc
link "$here/config/waybar/scripts/power-menu.sh" .config/waybar/scripts/power-menu.sh
# same files as before
for f in hypridle hyprlauncher hyprlock hyprpaper hyprtoolkit; do link "$dot/config/hypr/$f.conf" ".config/hypr/$f.conf"; done
for f in fan-profile gpu-mode bt-menu; do link "$dot/config/waybar/scripts/$f.sh" ".config/waybar/scripts/$f.sh"; done
link "$dot/config/waybar/style.css"  .config/waybar/style.css
link "$dot/config/kitty/kitty.conf"  .config/kitty/kitty.conf
link "$dot/config/dunst/dunstrc"      .config/dunst/dunstrc
link "$dot/config/fastfetch/config.jsonc" .config/fastfetch/config.jsonc
for f in settings.json themes/mono.json; do link "$dot/config/zed/$f" ".config/zed/$f"; done
link "$dot/config/imv/config"       .config/imv/config
for f in mpv.conf script-opts/osc.conf; do link "$dot/config/mpv/$f" ".config/mpv/$f"; done
for v in 3.0 4.0; do for f in gtk.css settings.ini; do link "$dot/config/gtk-$v/$f" ".config/gtk-$v/$f"; done; done   # Thunar
link "$dot/local/bin/screenshot"     .local/bin/screenshot
link "$dot/local/share/icons/default/index.theme" .local/share/icons/default/index.theme
link "$dot/home/bashrc"              .bashrc
link "$dot/home/bash_profile"        .bash_profile

# Firefox theme, in the profile Firefox actually uses
ff=.config/mozilla/firefox; [ -f "$HOME/$ff/installs.ini" ] || ff=.mozilla/firefox
prof="$(sed -n 's/^Default=//p' "$HOME/$ff/installs.ini" 2>/dev/null | head -n 1)"
if [ -n "$prof" ] && [ -d "$HOME/$ff/$prof" ]; then
  for f in user.js chrome/userChrome.css chrome/userContent.css; do link "$dot/firefox/$f" "$ff/$prof/$f"; done
else
  echo "Firefox: open it once, then rerun this for the theme" >&2
fi

wall="$HOME/Pictures/Wallpapers/current.png"
if [ ! -e "$wall" ]; then
  echo "~/Pictures/Wallpapers/current.png"
  [ "$dry" = 1 ] || install -Dm 644 "$here/wallpaper.png" "$wall"
fi

# dark mode for every app: GTK on Wayland and the desktop portal read these, not settings.ini
if [ "$dry" = 0 ] && command -v dconf >/dev/null; then
  i=/org/gnome/desktop/interface
  dconf write $i/color-scheme "'prefer-dark'"
  dconf write $i/gtk-theme    "'adw-gtk3-dark'"
  dconf write $i/icon-theme   "'Papirus-Dark'"
  dconf write $i/cursor-theme "'Bibata-Modern-Classic'"
  dconf write $i/cursor-size  24
  dconf write $i/font-name    "'Adwaita Sans 11'"
  dconf write $i/monospace-font-name "'JetBrainsMono Nerd Font 11'"
fi

if [ "$dry" = 0 ] && command -v systemctl >/dev/null; then
  systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service ||
    echo "sound: rerun this after packages.sh" >&2
fi
echo "Done. Log in on a TTY and run: start-hyprland"
