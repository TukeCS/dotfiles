#!/bin/sh
# kitty's colours on the login console (dark grey is the window border colour)
[ "$TERM" = linux ] || exit 0
i=0
for c in 0b0d10 ff6961 7fd88f e8c477 6cb0f5 c79bf0 6fd0d8 cfcfd4 \
         5a5a5f ff8a84 9be5a8 f2d594 92c6fa d8b6f6 93dfe5 f5f5f7; do
  printf '\033]P%x%s' "$i" "$c"
  i=$((i + 1))
done
printf '\033[2J\033[H'
