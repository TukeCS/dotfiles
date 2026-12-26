#!/usr/bin/env bash
# Power menu in hyprlauncher; hyprshutdown closes apps properly before leaving Hyprland.
choice="$(printf 'Lock\nLog out\nSuspend\nReboot\nShut down\n' | hyprlauncher -m)"
case "$choice" in
  *Lock*)        pidof hyprlock || hyprlock ;;
  *"Log out"*)   hyprshutdown -t 'Logging out...' ;;
  *Suspend*)     systemctl suspend ;;
  *Reboot*)      hyprshutdown -t 'Restarting...' -p 'systemctl reboot' ;;
  *"Shut down"*) hyprshutdown -t 'Shutting down...' -p 'systemctl poweroff' ;;
esac
