#!/usr/bin/env bash
# Bluetooth menu in hyprlauncher, using bluetoothctl.
# Click a device to connect / pair it, click a connected one to disconnect or forget it.

menu() { hyprlauncher -m; }   # options on stdin, prints the chosen line
notify() { command -v notify-send >/dev/null && notify-send -a bluetooth "$@"; }
bt() { timeout "${BT_TIMEOUT:-10}" bluetoothctl "$@"; }

icon_for() {
  case "$1" in
    audio-headset|audio-headphones) echo "󰋋" ;;
    audio-card)                     echo "󰓃" ;;
    input-mouse)                    echo "󰍽" ;;
    input-keyboard)                 echo "󰌌" ;;
    input-gaming)                   echo "󰊴" ;;
    phone)                          echo "󰏲" ;;
    computer)                       echo "󰟀" ;;
    *)                              echo "󰂯" ;;
  esac
}

main() {
  if ! bt show | grep -q "Powered: yes"; then
    case "$(printf '󰂯  Turn Bluetooth on\n' | menu)" in
      *on) rfkill unblock bluetooth 2>/dev/null; bt power on >/dev/null && notify "Bluetooth on" ;;
    esac
    return
  fi

  local -a macs names states labels
  local paired; paired=$(bt devices Paired | awk '{print $2}')
  while read -r _ mac name; do
    [ -z "$mac" ] && continue
    local info; info=$(bt info "$mac")
    local ico; ico=$(icon_for "$(sed -n 's/^\s*Icon: //p' <<<"$info")")
    local state="new" extra="  (new)"
    if grep -qx "$mac" <<<"$paired"; then state="paired"; extra=""; fi
    if grep -q "Connected: yes" <<<"$info"; then
      state="connected"; extra="  ✓"
      local bat; bat=$(sed -n 's/.*Battery Percentage:.*(\([0-9]*\)).*/\1/p' <<<"$info")
      [ -n "$bat" ] && extra="  ${bat}%$extra"
    fi
    macs+=("$mac"); names+=("$name"); states+=("$state")
    labels+=("$ico  $name$extra")
  done < <(bt devices)

  # connected first, then paired, then new
  local -a order=()
  for want in connected paired new; do
    for i in "${!states[@]}"; do [ "${states[$i]}" = "$want" ] && order+=("$i"); done
  done

  local extra=$'󰑐  Scan for devices\n󰂲  Turn Bluetooth off'
  local choice
  choice=$( { for i in "${order[@]}"; do printf '%s\n' "${labels[$i]}"; done; printf '%s\n' "$extra"; } | menu) || return
  case "$choice" in
    "") return ;;
    *"Scan for devices")
      notify "Scanning for 10 seconds…" "Put your device in pairing mode"
      BT_TIMEOUT=12 bt --timeout 10 scan on >/dev/null 2>&1; main; return ;;
    *"Turn Bluetooth off") bt power off >/dev/null && notify "Bluetooth off"; return ;;
  esac

  local i pick=""
  for i in "${order[@]}"; do [ "${labels[$i]}" = "$choice" ] && { pick=$i; break; }; done
  [ -n "$pick" ] || return
  i=$pick
  local mac=${macs[$i]} name=${names[$i]} state=${states[$i]}

  case "$state" in
    connected)
      case "$(printf '󰂲  Disconnect\n󰆴  Forget device\n' | menu)" in
        *Disconnect) bt disconnect "$mac" >/dev/null && notify "Disconnected" "$name" ;;
        *Forget*)    bt remove "$mac" >/dev/null && notify "Forgot device" "$name" ;;
      esac ;;
    paired)
      notify "Connecting…" "$name"
      if bt connect "$mac" | grep -q "Connection successful"; then notify "Connected" "$name"
      else notify -u critical "Couldn't connect" "$name"; fi ;;
    new)
      notify "Pairing…" "$name"
      if BT_TIMEOUT=30 bt pair "$mac" | grep -qiE "Pairing successful|AlreadyExists"; then
        bt trust "$mac" >/dev/null
        if bt connect "$mac" | grep -q "Connection successful"; then notify "Connected" "$name"
        else notify "Paired" "$name (connect it from the menu)"; fi
      else
        notify -u critical "Pairing failed" "$name: if it needs a PIN, use bluetoothctl in a terminal"
      fi ;;
  esac
}

main
