# dotfiles

Hyprland setup for Arch Linux. **"mono"**: near-black and grey, flat and solid (no glow, no see-through
windows where you work), one muted rust accent taken from the Rust-logo wallpaper. The colour lives where
it carries meaning: code in Neovim and the terminal use **gruvbox-material** hues, and the Waybar
status icons use the same ones. JetBrains Mono everywhere.

| Part | What |
|---|---|
| Window manager | Hyprland (Lua config): 1px borders, muted rust on the focused window, no glow, solid windows |
| Bar | Waybar: flat dark islands, coloured status icons, rust underline on the active workspace |
| Launcher / notifications | rofi, mako: solid dark panels, grey borders |
| Terminal | Ghostty, solid background, gruvbox-material palette + fastfetch, bash prompt |
| Git | diffs through `delta` (line numbers, word-level changes) in gruvbox-material |
| Editor | Neovim (Rust / Zig / Python / C / C++): gruvbox-material on near-black, F5–F8 build/run/test/lint, debugger |
| Zed | "Rust Dark": warm brown-black, rust-orange keywords and focus border, patina-green types |
| Lock / login / boot | hyprlock, Ly and GRUB, all drawn from the wallpaper |
| Apps | GTK + Qt/KDE colour schemes (Dolphin, Kdenlive, file dialogs), btop, mpv controls |
| Cursor | Bibata Modern Classic (black, thin white edge) everywhere: Hyprland, GTK, Qt, X11 |
| Browser | Firefox `userChrome.css` / `userContent.css` (websites untouched) |
| Wallpaper | `wallpapers/rust.png`, managed by `livewall` (still or animated) |

## Install

```sh
git clone https://github.com/TukeCS/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

A menu lets you pick what to apply. Parts whose app is installed are pre-selected; GRUB is only
pre-selected if you already use this theme, since it touches the boot menu. Packages are installed
only for the parts you pick (pacman, plus `mpvpaper` from the AUR if `yay`/`paru` is present).

### NixOS

```sh
~/dotfiles/nixos/setup.sh
```

Installs `nixos/desktop.nix` into `/etc/nixos`, rebuilds, then links the configs. This branch uses neutral greys
instead of the rust accent and kitty (dark blurred glass, no titlebar) and the programs Hyprland recommends (hyprlauncher, hyprpaper, hypridle, hyprpolkitagent, hyprshutdown, dunst) in place of rofi, mako and mpvpaper. Wallpapers: `graphite` (default),
`dusk`, `mist`; switch with `livewall set ~/dotfiles/wallpapers/dusk.png`.

| Command | Does |
|---|---|
| `./install.sh` | menu |
| `./install.sh --list` | show every part, whether its app is installed and whether the theme is applied / outdated |
| `./install.sh -y` | no menu: apply the pre-selected parts |
| `./install.sh --all` | everything, GRUB included (the exact setup) |
| `./install.sh --only nvim,terminal` | just those parts |
| `./install.sh --skip grub,ly` | everything pre-selected except those |
| `./install.sh --no-pkgs` | configs only, no packages |
| `./install.sh --dry-run` | show what would happen, change nothing |

Parts: `hyprland waybar rofi mako terminal git nvim zed btop mpv apps cursor firefox wallpaper ly grub`.

- Configs are **symlinks into this repo**, so edits show up in `git status`. Whatever was in the way is
  moved to `~/.dotfiles-backup/<date>/`. Rerunning is safe: things already linked are skipped.
- **Wallpaper**: copied to `~/Pictures/Wallpapers/current.png` only if you have none. Ly, GRUB and hyprlock
  are drawn from that file: after changing it, rerun `./install.sh --only ly,grub`.
- **Neovim**: plugins are restored at the exact versions in `lazy-lock.json`. LSP servers come from pacman
  (`rust-analyzer zls pyright ruff clang`, debugger `lldb-dap` from `lldb`). Machine-only plugins can go in
  `~/.config/nvim/lua/local_plugins.lua` (a Lua file returning lazy.nvim specs); it is not part of the repo.
- **Ly** files are copied to `/etc/ly/` with sudo (old ones kept as `.bak`). To make Ly your login screen:
  `sudo systemctl disable getty@tty2 && sudo systemctl enable ly@tty2`.
- **GRUB**: `system/grub/install.sh` installs `/etc/default/grub` (original kept as `.bak`), draws the theme
  and regenerates `grub.cfg`.
- After installing: close all Ghostty windows (`pkill ghostty`) and restart Firefox; Hyprland, Waybar and
  mako are reloaded for you.

## Keys

| Key | Action |
|---|---|
| `Super + R` | app launcher (hyprlauncher) |
| `Super + L` | lock screen |
| `Print` | screenshot of the whole screen |
| `Super + Print` | screenshot of a selected area |
| `Super + Shift + Print` | screenshot of the active window |

Screenshots are saved to `~/Pictures/Screenshots/Screenshot_YYYY-MM-DD_HH-MM-SS.png` and copied to the clipboard.

### Neovim

F5–F8 pick their commands from the file and project you're in. `q` closes the output window.

| Key | Rust (Cargo) | Zig (build.zig) | C (Makefile) | C++ (CMake) | Python |
|---|---|---|---|---|---|
| `F5` build | `cargo build --release` | `zig build -Doptimize=ReleaseFast` | `make -j` | Release build into `build/` | run file |
| `F6` run | `cargo run --release` | `zig build run -Doptimize=ReleaseFast` | `make run` | Release build, then `./build/<exe>` | run file |
| `F7` test | `cargo test` | `zig build test` | `make test` | `ctest` | `pytest` |
| `F8` lint | `cargo clippy` | `zig fmt --check .` | `clang-tidy` | `clang-tidy` | `ruff check` |

Debugging (`<space>d` + key):

| Key | Action |
|---|---|
| `<space>dd` | C++/CMake: Debug build into `build/debug`, then start the debugger on it |
| `<space>dc` | start (asks for the executable) / continue |
| `<space>db` / `<space>dB` | breakpoint / conditional breakpoint |
| `<space>dn` / `<space>di` / `<space>do` | step over / into / out |
| `<space>dr` | run to cursor |
| `<space>dl` | run last |
| `<space>dt` | stop |
| `<space>du` / `<space>de` | toggle debug UI / evaluate expression |

C++: `<space>cA` AST, `<space>cH` type hierarchy, `<space>cl` symbol info, `<space>ch` switch between source and header.
Press `<space>` and wait to see every key.

## Waybar

- **Fan profile**: click to cycle Quiet / Balanced / Performance (needs `asusctl`).
- **GPU mode**: click for a rofi menu (Hybrid / iGPU / dGPU). Shows `dGPU → Hybrid` while a switch waits for a reboot (needs `supergfxctl`; hidden otherwise).
- **Coffee cup**: idle inhibitor, keeps the screen awake.
- **Bluetooth icon**: click for a rofi menu (connect, pair, disconnect, forget, scan); right-click for bluetui.
- **Wi-Fi icon**: click for a rofi Wi-Fi menu (connect, password prompt, disconnect, forget); right-click for nmtui.
- **Power icon**: lock, logout, suspend, reboot, shutdown.

## fastfetch logo

The logo is generated from `config/fastfetch/logo-source.png` (a transparent PNG).
To use your own picture, remove its background (for example with `rembg`), then:

```sh
cd ~/.config/fastfetch
python make-ascii.py your.png logo-blocks.txt 38 --blocks        # full size
python make-ascii.py your.png logo-blocks-small.txt 24 --blocks  # medium terminals
python make-ascii.py your.png logo-blocks-tiny.txt 16 --blocks   # narrow terminals
```

`make-ascii.py` needs Pillow (`pacman -S python-pillow`).
The `fastfetch` shell function in `bashrc` picks the logo size that fits the terminal width.
