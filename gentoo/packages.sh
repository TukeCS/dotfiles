#!/usr/bin/env bash
# Step 1, as root on the new Gentoo: Hyprland and only what its config uses.
# Needs the plain systemd profile (the desktop one pulls in Qt, KDE and GNOME parts):
#   eselect profile set default/linux/amd64/23.0/systemd
#   ./packages.sh            asks before installing
#   ./packages.sh --pretend  only shows the list
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$(id -u)" = 0 ] || { echo "run this as root" >&2; exit 1; }
[[ "$(readlink -f /etc/portage/make.profile)" == */amd64/23.0/systemd ]] ||
  { echo "first run: eselect profile set default/linux/amd64/23.0/systemd" >&2; exit 1; }

# settings first, so the overlay limits are in place before the overlays are added
for f in package.use package.accept_keywords package.mask package.unmask; do
  mkdir -p "/etc/portage/$f"
  install -m 644 "$here/portage/$f" "/etc/portage/$f/hyprland"
done

emerge "${1:---ask}" --noreplace app-eselect/eselect-repository dev-vcs/git   # does nothing if both are there
for r in guru hyproverlay FireBurn; do   # Hyprland is no longer in the main Gentoo tree
  [ -d "/var/db/repos/$r" ] && continue
  eselect repository enable "$r"
  emaint sync -r "$r"
done

mapfile -t pkgs < <(grep -vE '^(#|$)' "$here/portage/world")
emerge "${1:---ask}" --verbose --noreplace --changed-use --deep "${pkgs[@]}"
