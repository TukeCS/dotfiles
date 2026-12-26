#!/usr/bin/env bash
# Dotfiles installer: "mono" theme for Hyprland + Waybar + rofi + mako + Ghostty + git + Neovim +
# Zed + btop + GTK/Qt apps + Firefox + Ly + GRUB. Pick what to apply from a menu, or with flags.
#
#   ./install.sh                  menu: choose parts (installed apps are pre-selected)
#   ./install.sh -y               no menu: apply the pre-selected parts
#   ./install.sh --all            everything (GRUB included)
#   ./install.sh --only nvim,terminal
#   ./install.sh --skip grub,ly
#   ./install.sh --no-pkgs        don't install packages, only apply configs
#   ./install.sh --dry-run        show what would happen, change nothing
#   ./install.sh --list           show each part and whether it is applied
#
# Configs are symlinked into this repo, so edits show up in `git status`. Anything already in
# the way is moved to ~/.dotfiles-backup/<date>/ first. Safe to rerun.
set -euo pipefail

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y-%m-%d_%H-%M-%S)"
WALLDIR="$HOME/Pictures/Wallpapers"
WALL="$WALLDIR/current.png"

if [ -t 1 ]; then
  B=$'\033[1m' D=$'\033[2m' R=$'\033[0m' ACC=$'\033[38;2;179;90;53m' GRN=$'\033[32m' YEL=$'\033[33m' RED=$'\033[31m'
else B= D= R= ACC= GRN= YEL= RED=; fi
say()  { printf '%s==>%s %s\n' "$B$ACC" "$R" "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '%s!!%s %s\n' "$B$YEL" "$R" "$*"; }
die()  { printf '%serror:%s %s\n' "$B$RED" "$R" "$*" >&2; exit 1; }

# ---------------------------------------------------------------- the parts you can pick
PARTS=(hyprland waybar rofi mako terminal git nvim zed btop mpv apps cursor firefox wallpaper ly grub)
declare -A DESC PKG AUR
DESC[hyprland]="Hyprland, hyprlock, screenshot + wallpaper scripts"
DESC[waybar]="Waybar status bar"
DESC[rofi]="rofi app launcher"
DESC[mako]="mako notifications"
DESC[terminal]="kitty, fastfetch, bash prompt"
DESC[git]="git diffs through delta, gruvbox-material colours"
DESC[nvim]="Neovim: gruvbox-material, LSPs, locked plugins"
DESC[zed]="Zed editor: Rust Dark theme"
DESC[btop]="btop system monitor theme"
DESC[mpv]="mpv on-screen controls and messages"
DESC[cursor]="Bibata Modern Classic cursor (AUR)"
DESC[apps]="GTK + Qt/KDE app colours (Dolphin, file dialogs)"
DESC[firefox]="Firefox UI theme (websites untouched)"
DESC[wallpaper]="Graphite wallpaper (only if you have none yet)"
DESC[ly]="Ly login screen, drawn from the wallpaper (sudo)"
DESC[grub]="GRUB boot menu, drawn from the wallpaper (sudo)"

PKG[hyprland]="hyprland hyprpaper hyprlock hyprlauncher xdg-desktop-portal-hyprland xdg-desktop-portal-gtk grim slurp wl-clipboard brightnessctl playerctl ttf-jetbrains-mono-nerd python mpv"
PKG[waybar]="waybar pulsemixer bluetui networkmanager ttf-jetbrains-mono-nerd"
PKG[rofi]="rofi breeze-icons"
PKG[mako]="mako libnotify"
PKG[terminal]="kitty fastfetch less ttf-jetbrains-mono-nerd"
PKG[git]="git git-delta"
PKG[nvim]="neovim git ripgrep fd gcc rust-analyzer zls pyright ruff clang lldb"
PKG[zed]="zed"
PKG[btop]="btop"
PKG[mpv]="mpv ttf-jetbrains-mono-nerd"
PKG[cursor]=""
PKG[apps]="qt5ct qt6ct qt6-wayland breeze breeze-icons dolphin"
PKG[firefox]="firefox"
PKG[wallpaper]=""
PKG[ly]="ly python ffmpeg"
PKG[grub]="python ffmpeg"

# from the AUR, with yay or paru (skipped with a note if neither is installed)
AUR[hyprland]="mpvpaper"          # only for animated wallpapers
AUR[cursor]="bibata-cursor-theme-bin"

# is the program for this part on the machine?
installed() {
  case "$1" in
    hyprland) command -v Hyprland >/dev/null || command -v hyprctl >/dev/null ;;
    terminal) command -v kitty >/dev/null ;;
    zed)      command -v zeditor >/dev/null || command -v zed >/dev/null ;;
    cursor)   [ -d /usr/share/icons/Bibata-Modern-Classic ] ;;
    apps)     command -v dolphin >/dev/null || command -v qt6ct >/dev/null || [ -d "$HOME/.config/gtk-3.0" ] ;;
    wallpaper) return 0 ;;
    ly)       [ -d /etc/ly ] || command -v ly >/dev/null ;;
    grub)     [ -d /boot/grub ] && command -v grub-mkconfig >/dev/null ;;
    *)        command -v "$1" >/dev/null ;;
  esac
}

# "src|dest" pairs a part links
links() {
  local d f
  case "$1" in
    hyprland) d="config/hypr config/dunst"; echo "local/bin/screenshot|$HOME/.local/bin/screenshot"
              echo "local/bin/livewall|$HOME/.local/bin/livewall" ;;
    waybar)   d="config/waybar" ;;
    rofi)     d="config/rofi" ;;
    mako)     d="config/mako" ;;
    terminal) d="config/kitty config/fastfetch"
              echo "home/bashrc|$HOME/.bashrc"; echo "home/bash_profile|$HOME/.bash_profile" ;;
    git)      d="config/git" ;;
    nvim)     d="config/nvim" ;;
    zed)      d="config/zed" ;;
    btop)     d="config/btop" ;;
    mpv)      d="config/mpv" ;;
    cursor)   echo "config/kcminputrc|$HOME/.config/kcminputrc"
              echo "local/share/icons/default/index.theme|$HOME/.local/share/icons/default/index.theme" ;;
    apps)     d="config/gtk-3.0 config/gtk-4.0 config/qt5ct config/qt6ct"
              echo "config/kdeglobals|$HOME/.config/kdeglobals"
              echo "local/share/color-schemes/Oxide.colors|$HOME/.local/share/color-schemes/Oxide.colors" ;;
    firefox)  local p; p="$(firefox_profile)" || return 0
              echo "firefox/user.js|$p/user.js"
              echo "firefox/chrome/userChrome.css|$p/chrome/userChrome.css"
              echo "firefox/chrome/userContent.css|$p/chrome/userContent.css" ;;
    *) d="" ;;
  esac
  for d in ${d:-}; do
    while IFS= read -r -d '' f; do
      case "$f" in *.in) continue ;; esac
      echo "${f#$DOT/}|$HOME/.config/${f#$DOT/config/}"
    done < <(find "$DOT/$d" -type f -print0 | sort -z)
  done
}

firefox_profile() {   # the profile Firefox actually uses
  local dir prof=""
  for dir in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [ -d "$dir" ] || continue
    [ -f "$dir/installs.ini" ] && prof="$(grep -m1 '^Default=' "$dir/installs.ini" | cut -d= -f2-)"
    [ -n "$prof" ] || [ ! -f "$dir/profiles.ini" ] || prof="$(awk -F= '/^\[/{p=""} $1=="Path"{p=$2} $1=="Default"&&$2=="1"&&p{print p; exit}' "$dir/profiles.ini")"
    [ -n "$prof" ] || prof="$(cd "$dir" && ls -d *.default-release 2>/dev/null | head -1)"
    [ -n "$prof" ] && [ -d "$dir/$prof" ] && { echo "$dir/$prof"; return 0; }
  done
  return 1
}

# applied / partly / no
status() {
  local p="$1" total=0 ok=0 src dest
  case "$p" in
    wallpaper) [ -f "$WALL" ] && { cmp -s "$WALL" "$DOT/wallpapers/graphite.png" && echo applied || echo "own wallpaper"; } || echo no; return ;;
    ly)   if ! cmp -s /etc/ly/config.ini "$DOT/system/ly/config.ini" 2>/dev/null; then echo no
          elif cmp -s /etc/ly/startup.sh "$DOT/system/ly/startup.sh"; then echo applied
          else echo outdated; fi; return ;;
    grub) if ! grep -qs '^GRUB_THEME=.*/glass/' /etc/default/grub; then echo no
          elif grep -qs 'no glow' /boot/grub/themes/glass/theme.txt; then echo applied
          else echo outdated; fi; return ;;
    firefox) firefox_profile >/dev/null || { echo "no profile yet"; return; } ;;
  esac
  while IFS='|' read -r src dest; do
    total=$((total + 1))
    [ "$(readlink -f "$dest" 2>/dev/null)" = "$DOT/$src" ] && ok=$((ok + 1))
  done < <(links "$p")
  if [ "$ok" = "$total" ] && [ "$total" -gt 0 ]; then echo applied
  elif [ "$ok" -gt 0 ]; then echo "partly ($ok/$total)"
  else echo no; fi
}

# pre-selected in the menu: installed apps; GRUB only if you already use this theme
default_on() {
  case "$1" in
    grub)   grep -qs '^GRUB_THEME=.*/glass/' /etc/default/grub ;;
    cursor) return 0 ;;   # harmless, and it is what installs the cursor
    *)      installed "$1" ;;
  esac
}

# ---------------------------------------------------------------- arguments
DRY=0 YES=0 ALL=0 PKGS=1 LIST=0 ONLY="" SKIP="" MOVED=0
while [ $# -gt 0 ]; do
  case "$1" in
    -y|--yes) YES=1 ;;
    -a|--all) ALL=1 ;;
    -n|--dry-run) DRY=1 ;;
    -l|--list|--status) LIST=1 ;;
    --no-pkgs) PKGS=0 ;;
    --only) ONLY="${2:?--only needs a list, e.g. nvim,terminal}"; shift ;;
    --only=*) ONLY="${1#*=}" ;;
    --skip) SKIP="${2:?--skip needs a list, e.g. grub,ly}"; shift ;;
    --skip=*) SKIP="${1#*=}" ;;
    -h|--help) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; echo; echo "Parts: ${PARTS[*]}"; exit 0 ;;
    *) die "unknown option: $1 (see --help)" ;;
  esac
  shift
done
for p in ${ONLY//,/ } ${SKIP//,/ }; do
  [[ " ${PARTS[*]} " == *" $p "* ]] || die "unknown part '$p'. Parts: ${PARTS[*]}"
done

print_table() {
  local p st col inst icol
  printf "\n  %s%-10s %-52s %-10s %s%s\n" "$B" PART WHAT INSTALLED THEME "$R"
  for p in "${PARTS[@]}"; do
    installed "$p" && { inst=yes icol=$GRN; } || { inst=no icol=$D; }
    st="$(status "$p")"
    case "$st" in applied) col=$GRN ;; no) col=$D ;; *) col=$YEL ;; esac
    printf "  %-10s %-52s %s%-10s%s %s%s%s\n" "$p" "${DESC[$p]}" "$icol" "$inst" "$R" "$col" "$st" "$R"
  done
  echo
}

if [ "$LIST" = 1 ]; then print_table; exit 0; fi

# ---------------------------------------------------------------- choose
declare -A ON
for p in "${PARTS[@]}"; do
  if [ -n "$ONLY" ]; then [[ ",$ONLY," == *",$p,"* ]] && ON[$p]=1 || ON[$p]=0
  elif [ "$ALL" = 1 ]; then ON[$p]=1
  else default_on "$p" && ON[$p]=1 || ON[$p]=0; fi
  [[ ",$SKIP," == *",$p,"* ]] && ON[$p]=0
done

menu_text() {
  local p tag
  for p in "${PARTS[@]}"; do
    tag=""
    if ! installed "$p"; then
      [ "$PKGS" = 1 ] && [ -n "${PKG[$p]}" ] && tag=" (not installed: will install)" || tag=" (not installed)"
    fi
    printf '%s\n' "$p" "${DESC[$p]}$tag [$(status "$p")]"
  done
}

choose_whiptail() {
  local args=() p desc out
  while IFS= read -r p && IFS= read -r desc; do
    args+=("$p" "$desc" "$([ "${ON[$p]}" = 1 ] && echo ON || echo OFF)")
  done < <(menu_text)
  out=$(whiptail --title "dotfiles: mono theme" --separate-output --checklist \
    "Space toggles, Enter applies. Pre-selected: what is installed on this machine." \
    22 100 ${#PARTS[@]} "${args[@]}" 3>&1 1>&2 2>&3) || { echo "cancelled"; exit 1; }
  for p in "${PARTS[@]}"; do ON[$p]=0; done
  for p in $out; do ON[$p]=1; done
}

choose_plain() {
  local i p desc ans descs=()
  while IFS= read -r p && IFS= read -r desc; do descs+=("$desc"); done < <(menu_text)
  while :; do
    echo; say "Choose what to apply"
    for i in "${!PARTS[@]}"; do
      p=${PARTS[$i]}
      printf "  %2d) [%s] %-10s %s\n" $((i + 1)) "$([ "${ON[$p]}" = 1 ] && echo "${GRN}x${R}" || echo " ")" "$p" "${D}${descs[$i]}${R}"
    done
    printf "\n  numbers toggle (e.g. 3 5), a = all, n = none, Enter = apply, q = quit: "
    read -r ans || exit 1
    case "$ans" in
      "") break ;;
      q) exit 0 ;;
      a) for p in "${PARTS[@]}"; do ON[$p]=1; done ;;
      n) for p in "${PARTS[@]}"; do ON[$p]=0; done ;;
      *) for i in $ans; do
           [[ "$i" =~ ^[0-9]+$ ]] && [ "$i" -ge 1 ] && [ "$i" -le ${#PARTS[@]} ] || continue
           p=${PARTS[$((i - 1))]}; ON[$p]=$((1 - ON[$p]))
         done ;;
    esac
  done
}

if [ -z "$ONLY" ] && [ "$ALL" = 0 ] && [ "$YES" = 0 ] && [ -t 0 ]; then
  if command -v whiptail >/dev/null; then choose_whiptail; else choose_plain; fi
fi

SEL=(); for p in "${PARTS[@]}"; do [ "${ON[$p]}" = 1 ] && SEL+=("$p"); done
[ ${#SEL[@]} -gt 0 ] || { echo "Nothing selected."; exit 0; }
on() { [ "${ON[$1]:-0}" = 1 ]; }
run() { if [ "$DRY" = 1 ]; then info "${D}would run:${R} $*"; else "$@"; fi; }

say "Applying: ${SEL[*]}"
[ "$DRY" = 1 ] && info "${YEL}dry run: nothing is changed${R}"

# ---------------------------------------------------------------- steps
missing_aur() {
  command -v pacman >/dev/null || return 0
  local s a
  for s in "${SEL[@]}"; do for a in ${AUR[$s]:-}; do pacman -Qq "$a" >/dev/null 2>&1 || echo "$a"; done; done
}
missing_pkgs() {   # packages the selected parts need that are not installed yet
  command -v pacman >/dev/null || return 0
  local p
  for p in $(for s in "${SEL[@]}"; do echo ${PKG[$s]}; done | sort -u); do
    pacman -Qq "$p" >/dev/null 2>&1 || echo "$p"
  done
}
need_sudo() { on ly || on grub || { [ "$PKGS" = 1 ] && [ -n "$(missing_pkgs)$(missing_aur)" ]; }; }
if [ "$DRY" = 0 ] && need_sudo && [ "$(id -u)" != 0 ]; then
  say "Some steps need sudo (packages / login screen / boot menu)"
  if ! sudo -n true 2>/dev/null && [ ! -t 0 ]; then
    die "sudo needs your password but there is no terminal to ask in. Run this from a normal terminal window, or pick parts that don't need sudo (e.g. --skip ly,grub --no-pkgs)."
  fi
  sudo -v || die "sudo failed"
fi

install_packages() {
  local p list=()
  for p in "${SEL[@]}"; do list+=(${PKG[$p]}); done
  install_aur
  [ ${#list[@]} -gt 0 ] || return 0
  if ! command -v pacman >/dev/null; then
    warn "Not Arch (no pacman): install these yourself: $(printf '%s\n' "${list[@]}" | sort -u | tr '\n' ' ')"
    return 0
  fi
  local missing=($(missing_pkgs))
  if [ ${#missing[@]} -eq 0 ]; then say "Packages: all already installed"; else
    say "Installing packages: ${missing[*]}"
    run sudo pacman -S --needed --noconfirm "${missing[@]}" || warn "some packages failed; continuing"
  fi
}

install_aur() {
  command -v pacman >/dev/null || return 0
  local p a want=() helper
  for p in "${SEL[@]}"; do
    for a in ${AUR[$p]:-}; do pacman -Qq "$a" >/dev/null 2>&1 || want+=("$a"); done
  done
  [ ${#want[@]} -gt 0 ] || return 0
  helper="$(command -v yay || command -v paru || true)"
  if [ -z "$helper" ]; then
    warn "AUR packages skipped (no yay/paru): ${want[*]}"
    return 0
  fi
  say "Installing from the AUR: ${want[*]}"
  run "$helper" -S --needed --noconfirm "${want[@]}" || warn "some AUR packages failed; continuing"
}

link() {   # back up whatever is at dest, then symlink it to the repo
  local src="$DOT/$1" dest="$2"
  [ "$(readlink -f "$dest" 2>/dev/null)" = "$src" ] && return 0
  if [ "$DRY" = 1 ]; then info "${D}would link${R} ${dest/#$HOME/\~}"; return 0; fi
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP/$(dirname "${dest#$HOME/}")"
    mv "$dest" "$BACKUP/${dest#$HOME/}"
    MOVED=1
  fi
  ln -s "$src" "$dest"
  info "linked ${dest/#$HOME/\~}"
}

link_part() {
  local src dest n=0
  while IFS='|' read -r src dest; do link "$src" "$dest"; n=$((n + 1)); done < <(links "$1")
  [ "$n" -gt 0 ] || [ "$1" != firefox ] || warn "No Firefox profile yet: open Firefox once, then rerun with --only firefox"
}

apply_wallpaper() {
  if [ -f "$WALL" ]; then
    cmp -s "$WALL" "$DOT/wallpapers/graphite.png" && return 0
    info "keeping your own wallpaper (${WALL/#$HOME/\~}); the repo one is in wallpapers/graphite.png"
    return 0
  fi
  run mkdir -p "$WALLDIR"
  run cp "$DOT/wallpapers/graphite.png" "$WALL"
  info "wallpaper -> ${WALL/#$HOME/\~}"
}

apply_apps() {
  local q
  for q in qt5ct qt6ct; do   # these need an absolute path, so they are written, not linked
    if [ "$DRY" = 1 ]; then info "${D}would write${R} ~/.config/$q/$q.conf"; continue; fi
    mkdir -p "$HOME/.config/$q"
    [ -e "$HOME/.config/$q/$q.conf" ] && { mkdir -p "$BACKUP/.config/$q"; cp "$HOME/.config/$q/$q.conf" "$BACKUP/.config/$q/"; }
    sed "s|@HOME@|$HOME|g" "$DOT/config/$q/$q.conf.in" > "$HOME/.config/$q/$q.conf"
  done
  if [ "$DRY" = 0 ]; then
    command -v kwriteconfig6 >/dev/null && {
      kwriteconfig6 --file dolphinrc --group UiSettings --key ColorScheme Oxide
      kwriteconfig6 --file kdenliverc --group UiSettings --key ColorScheme Oxide; } || true
    command -v gsettings >/dev/null && gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
  fi
}

apply_cursor() {   # GTK + Hyprland pick it up from their configs; this applies it right now
  [ "$DRY" = 1 ] && return 0
  [ -d /usr/share/icons/Bibata-Modern-Classic ] || [ -d /run/current-system/sw/share/icons/Bibata-Modern-Classic ] || { warn "Bibata cursor not installed yet (AUR: bibata-cursor-theme-bin)"; return 0; }
  command -v gsettings >/dev/null && gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Classic 2>/dev/null || true
  [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && hyprctl setcursor Bibata-Modern-Classic 24 >/dev/null 2>&1 || true
}

apply_nvim() {   # plugins at the exact versions in lazy-lock.json
  command -v nvim >/dev/null || { warn "neovim not installed: plugins install on first launch"; return 0; }
  say "Neovim: installing plugins at the locked versions"
  if [ "$DRY" = 1 ]; then info "${D}would run:${R} nvim --headless +Lazy! restore +qa"; return 0; fi
  nvim --headless "+Lazy! restore" +qa >/dev/null 2>&1 || warn "plugin restore failed; open nvim and run :Lazy restore"
}

apply_ly() {
  installed ly || { warn "ly is not installed: skipping the login screen"; return 0; }
  local tmp f changed=0
  tmp="$(mktemp -d)"
  cp "$DOT/system/ly/config.ini" "$DOT/system/ly/startup.sh" "$tmp/"
  if [ -f "$WALL" ] && command -v ffmpeg >/dev/null; then
    python3 "$DOT/system/ly/make-ly-art.py" "$WALL" "$tmp" >/dev/null
  else
    warn "no wallpaper (or ffmpeg): Ly gets a plain black background"
    sed -i 's/^animation = .*/animation = none/' "$tmp/config.ini"
  fi
  for f in "$tmp"/*; do cmp -s "$f" "/etc/ly/${f##*/}" || changed=1; done
  if [ "$changed" = 1 ]; then
    say "Ly: installing the login screen to /etc/ly"
    for f in config.ini startup.sh; do [ -e "/etc/ly/$f" ] && run sudo cp "/etc/ly/$f" "/etc/ly/$f.bak"; done
    for f in "$tmp"/*; do
      case "$f" in *.sh) run sudo install -m 755 "$f" /etc/ly/ ;; *) run sudo install -m 644 "$f" /etc/ly/ ;; esac
    done
  else info "Ly is already up to date"; fi
  rm -rf "$tmp"
  systemctl is-enabled --quiet 'ly@tty2.service' 2>/dev/null || systemctl is-enabled --quiet ly.service 2>/dev/null ||
    warn "Ly is not enabled. To use it: sudo systemctl disable getty@tty2 && sudo systemctl enable ly@tty2"
}

apply_grub() {
  installed grub || { warn "GRUB not found (/boot/grub + grub-mkconfig): skipping the boot menu"; return 0; }
  say "GRUB: drawing the boot menu from the wallpaper and regenerating grub.cfg"
  run sudo "$DOT/system/grub/install.sh"
}

reload_running() {
  [ "$DRY" = 1 ] && return 0
  if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    on hyprland && hyprctl reload >/dev/null 2>&1 || true
    on waybar && pkill -SIGUSR2 -x waybar 2>/dev/null || true
    on mako && makoctl reload 2>/dev/null || true
  fi
}

[ "$PKGS" = 1 ] && install_packages
chmod +x "$DOT/local/bin/"* "$DOT"/config/waybar/scripts/*.sh 2>/dev/null || true

on wallpaper && { say "Wallpaper"; apply_wallpaper; }
for p in hyprland waybar rofi mako terminal git nvim zed btop mpv apps cursor firefox; do
  on "$p" || continue
  say "$p"
  link_part "$p"
  case "$p" in apps) apply_apps ;; nvim) apply_nvim ;; cursor) apply_cursor ;; esac
done
on ly && apply_ly
on grub && apply_grub
reload_running

echo
say "Done."
[ "$MOVED" = 1 ] && info "replaced files were saved in ${BACKUP/#$HOME/\~}"
on terminal && info "terminal: open a new kitty window to see the new config"
on firefox && info "firefox: restart it to load the theme"
on zed && info "zed: pick Rust Dark with 'theme selector: toggle'"
on hyprland && [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && info "log in to Hyprland to see it"
exit 0
