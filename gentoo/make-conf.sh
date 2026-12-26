#!/usr/bin/env bash
# As root: add two settings to the end of make.conf. Changes nothing that is already there.
set -euo pipefail
f="${1:-/etc/portage/make.conf}"
if grep -qE '^\s*(PORTAGE_SCHEDULING_POLICY|FEATURES)=' "$f"; then
  echo "$f already sets one of these, not touching it:" >&2
  grep -nE '^\s*(PORTAGE_SCHEDULING_POLICY|FEATURES)=' "$f" >&2; exit 1
fi
cp -a --backup=numbered "$f" "$f.orig"
cat >> "$f" <<'EOF'

# compiles only use CPU time nothing else wants, so the desktop stays smooth
PORTAGE_SCHEDULING_POLICY="idle"
# install finished packages while others are still compiling
FEATURES="parallel-install"
EOF
echo "Done. The old file is $f.orig"
