#!/usr/bin/env bash
# Power menu in hyprlauncher (systemd)
choice="$(printf 'Lock\nLog out\nSuspend\nReboot\nShut down\n' | hyprlauncher -m)"
case "$choice" in
  *Lock*)        pidof hyprlock || hyprlock ;;
  *"Log out"*)   hyprctl dispatch 'hl.dsp.exit()' ;;
  *Suspend*)     systemctl suspend ;;
  *Reboot*)      systemctl reboot ;;
  *"Shut down"*) systemctl poweroff ;;
esac
