#!/usr/bin/env bash
# As root: shorter GRUB menu with bootable snapshots, and no sleep during emerge.
# Adds new files and one block at the end of /etc/default/grub; older versions are kept as *.orig.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$(id -u)" = 0 ] || { echo "run this as root" >&2; exit 1; }
[ "$(findmnt -no FSROOT /)" = /@ ] && mountpoint -q /.snapshots || { echo "expected / on @ and /.snapshots mounted" >&2; exit 1; }
if pgrep -f '/emerge( |$)' >/dev/null; then echo "wait for the running emerge to finish first" >&2; exit 1; fi

add() {   # source, destination
  if [ -e "$2" ]; then
    cmp -s "$1" "$2" && return
    grep -qE 'rootsnap|EMERGE_WRAPPED|BitLocker' "$2" || { echo "$2 already exists, not touching it" >&2; exit 1; }
  fi
  install -Dm 755 "$1" "$2"
}
add "$here/rootsnap"            /usr/local/sbin/rootsnap
add "$here/emerge"              /usr/local/bin/emerge
add "$here/grub.d/21_snapshots" /etc/grub.d/21_snapshots
# 42_windows: a Windows entry that is already there; one is enough
[ -e /etc/grub.d/42_windows ] || add "$here/grub.d/22_windows" /etc/grub.d/22_windows

if ! grep -q '^GRUB_DISABLE_BOOTNEXT=' /etc/default/grub; then
  cp -a --backup=numbered /etc/default/grub /etc/default/grub.orig
  printf '\n%s\n' '# short menu: no entry per firmware boot option, no recovery entries' \
    'GRUB_DISABLE_BOOTNEXT=true' 'GRUB_DISABLE_RECOVERY=true' >> /etc/default/grub
fi

rootsnap create manual >/dev/null
# build next to the live menu, and only swap it in if it has a Gentoo entry
new=/boot/grub/grub.cfg.test
grub-mkconfig -o "$new"
grep -q "^menuentry 'Gentoo" "$new" && grep -q 'rootflags=subvol=@ ' "$new" ||
  { echo "the new menu looks wrong, keeping the old one (see $new)" >&2; exit 1; }
cp -a --backup=numbered /boot/grub/grub.cfg /boot/grub/grub.cfg.orig
mv "$new" /boot/grub/grub.cfg
echo; echo "GRUB menu:"; grep -oE "^\s*(menuentry|submenu) '[^']*'" /boot/grub/grub.cfg /boot/grub/snapshots.cfg | sed 's/^[^:]*://'
