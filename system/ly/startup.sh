#!/bin/sh
# Runs before Ly takes over the TTY.
# The Linux console only has 16 colours, so the palette itself is replaced with
# colours picked from the wallpaper (/etc/ly/palette, written by make-ly-art.py).
# Slots Ly's UI uses stay fixed: 0 black, 2 rust (border), 7 cream (text), 9 red (errors).

[ "$TERM" = "linux" ] || exit 0

PALETTE=/etc/ly/palette
if [ -r "$PALETTE" ]; then
	COLORS=$(cat "$PALETTE")
else
	COLORS="000000 ea6962 b35a35 d8a657 7daea3 d3869b 89b482 d6d6d6 5e5e5e ea6962 e78a4e e3b871 95c1b7 dfa0b2 a0c59a f2f2f2"
fi

i=0
for c in $COLORS; do
	printf "\033]P%x%s" "$i" "$c"
	i=$((i + 1))
done

clear # repaint the background with the new black
