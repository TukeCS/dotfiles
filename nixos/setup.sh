#!/usr/bin/env bash
# Set up these dotfiles on NixOS. Run from a normal terminal (asks for your sudo password).
#   1. copies nixos/desktop.nix to /etc/nixos and imports it from configuration.nix (.bak kept)
#   2. nixos-rebuild switch
#   3. links the configs with install.sh (replaced files go to ~/.dotfiles-backup/)
# Safe to rerun. If the rebuild fails, configuration.nix is put back and nothing is linked.
set -euo pipefail
DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF=/etc/nixos/configuration.nix
[ "$(id -u)" != 0 ] || { echo "run this as your user, not root" >&2; exit 1; }

added=0
sudo install -m 644 "$DOT/nixos/desktop.nix" /etc/nixos/desktop.nix
if ! grep -qF './desktop.nix' "$CONF"; then
  grep -qF './hardware-configuration.nix' "$CONF" || { echo "add ./desktop.nix to imports in $CONF, then rerun" >&2; exit 1; }
  sudo cp "$CONF" "$CONF.bak"
  sudo sed -i 's|^\( *\)\./hardware-configuration\.nix|&\n\1./desktop.nix|' "$CONF"
  added=1
fi
if ! sudo nixos-rebuild switch; then
  [ "$added" = 0 ] || sudo cp "$CONF.bak" "$CONF"
  echo "rebuild failed: no configs were linked" >&2; exit 1
fi

# not ly / grub: NixOS manages /etc/ly itself and this machine boots with systemd-boot
hash -r
"$DOT/install.sh" --no-pkgs --only hyprland,waybar,terminal,git,nvim,zed,btop,mpv,apps,cursor,firefox,wallpaper
echo
echo "Now log out (Super+M) and back in."
