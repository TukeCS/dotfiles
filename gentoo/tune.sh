#!/usr/bin/env bash
# As root: faster emerge. Changes EMERGE_DEFAULT_OPTS in make.conf, and builds in RAM (fstab).
# The old files are kept as *.orig.
#   ./tune.sh [make.conf] [fstab]   other files, to try it out: nothing gets mounted then
set -euo pipefail
conf="${1:-/etc/portage/make.conf}"; tab="${2:-/etc/fstab}"
[ "$(grep -c '^EMERGE_DEFAULT_OPTS=' "$conf")" = 1 ] || { echo "expected one EMERGE_DEFAULT_OPTS in $conf, not touching it" >&2; exit 1; }

# 4 packages at once: most of a build is one slow configure step. The load limit keeps it at 16 threads.
# keep-going: one failed package doesn't stop the rest. with-bdeps: also update build tools.
opts='EMERGE_DEFAULT_OPTS="--jobs=4 --load-average=16 --keep-going --with-bdeps=y"'
new="$(mktemp)"; trap 'rm -f "$new"' EXIT
sed "s|^EMERGE_DEFAULT_OPTS=.*|$opts|" "$conf" > "$new"
bash -n "$new"
if cmp -s "$new" "$conf"; then echo "$conf: already set"
else
  diff -u "$conf" "$new" || true
  cp -a --backup=numbered "$conf" "$conf.orig"; cat "$new" > "$conf"
fi

if grep -qE '^[^#]*[[:space:]]/var/tmp/portage[[:space:]]' "$tab"; then echo "$tab: already set"
else
  cp -a --backup=numbered "$tab" "$tab.orig"
  # 250 is portage. A limit, not reserved: it only uses what a build needs.
  printf '\n%s\n%s\n' '# emerge builds in RAM' \
    'tmpfs	/var/tmp/portage	tmpfs	size=32G,uid=250,gid=250,mode=775,noatime	0 0' >> "$tab"
  tail -n 2 "$tab"
fi
findmnt --verify --tab-file "$tab" | tail -n 1

if [ "$tab" = /etc/fstab ] && ! mountpoint -q /var/tmp/portage; then
  if pgrep -f '/emerge( |$)' >/dev/null; then echo "emerge is running: the RAM part starts at the next boot"
  else systemctl daemon-reload; mount /var/tmp/portage; fi
fi
echo "Done."
