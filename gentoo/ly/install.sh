#!/usr/bin/env bash
# As root: install Ly on tty2. Adds new files only; stops if one exists with other contents.
# tty1 keeps its normal login as a fallback.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$(id -u)" = 0 ] || { echo "run this as root" >&2; exit 1; }

add() {   # mode, source, destination
  if [ -e "$3" ]; then
    cmp -s "$2" "$3" && return
    echo "$3 already exists and differs, not touching it" >&2; exit 1
  fi
  install -Dm "$1" "$2" "$3"
}

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
echo 'x11-misc/ly -X' > "$tmp/use"
printf '%s\n' 'x11-misc/ly ~amd64' 'dev-lang/zig-bin ~amd64' > "$tmp/keywords"
add 644 "$tmp/use" /etc/portage/package.use/ly
add 644 "$tmp/keywords" /etc/portage/package.accept_keywords/ly
emerge --ask --oneshot --noreplace dev-lang/zig-bin:0.17   # only needed to build Ly
emerge --ask --noreplace x11-misc/ly::guru

add 755 "$here/palette.sh" /etc/ly/palette.sh
add 644 "$here/quiet-console.conf" /etc/sysctl.d/20-quiet-console.conf
if ! cmp -s "$here/config.ini" /etc/ly/config.ini; then
  cp -a --backup=numbered /etc/ly/config.ini /etc/ly/config.ini.orig
  install -m 644 "$here/config.ini" /etc/ly/config.ini
fi
ly --validate-config /etc/ly/config.ini
systemctl enable ly@tty2.service
echo "Done. Reboot to get Ly. To undo: systemctl disable ly@tty2.service"
