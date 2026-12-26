#!/usr/bin/env bash
# As root: set GENTOO_MIRRORS to the five fastest (tested Dec 2026). Changes nothing else in make.conf.
set -euo pipefail
f="${1:-/etc/portage/make.conf}"
[ "$(grep -c '^GENTOO_MIRRORS="' "$f")" = 1 ] || { echo "expected one GENTOO_MIRRORS in $f, not touching it" >&2; exit 1; }
new="$(mktemp)"; trap 'rm -f "$new"' EXIT
awk '
  /^GENTOO_MIRRORS="/ {
    print "GENTOO_MIRRORS=\"http://ftp.free.fr/mirrors/ftp.gentoo.org/ \\"
    print "    https://pkg.adfinis-on-exoscale.ch/gentoo/ \\"
    print "    https://ch.mirrors.cicku.me/gentoo/ \\"
    print "    https://mirror.init7.net/gentoo/ \\"
    print "    https://ftp.halifax.rwth-aachen.de/gentoo/\""
    skip = 1; sub(/^GENTOO_MIRRORS="/, "")
  }
  skip { if (/"/) skip = 0; next }
  { print }' "$f" > "$new"
bash -n "$new"
cmp -s "$new" "$f" && { echo "already set"; exit 0; }
diff -u "$f" "$new" || true
cp -a --backup=numbered "$f" "$f.orig"
cat "$new" > "$f"
echo "Done. The old file is $f.orig"
