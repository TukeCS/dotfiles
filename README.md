# dotfiles

Hyprland setup for Arch Linux. "Glow terminal": near-square (4px) frosted panels with a soft gold glow, gold accent with lake-blue highlights, JetBrains Mono everywhere, terminal-style touches (`❯` titles, `run:` launcher, `whoami` lock screen). Wallpaper (still or animated) is managed by `livewall`. The terminal and Neovim use the Rust-tuned "oxide" colours.

| Part | What |
|---|---|
| Login screen | Ly: your wallpaper as full-screen block art, dark box with a gold border |
| Window manager | Hyprland (Lua config), hyprpaper |
| Lock screen | hyprlock: the wallpaper with the same frosted card and corner clock as the login screen |
| Bar | Waybar with fan-profile (asusctl), GPU mode (supergfxctl), power menu |
| Launcher | rofi |
| Terminal | ghostty + fastfetch with a block-art logo |
| Notifications | mako |
| Editor | Neovim (Rust / Zig / Python / C / C++): transparent, Icelandic syntax colours, F5–F8 build/run/test/lint, debugger |
| Monitor | btop with a matching theme (opened from the CPU/memory modules) |
| Shell | bash prompt and man pages in the same colours |
| Theme | Qt/KDE colour scheme (Dolphin etc.) and GTK, both in the golden hour palette |
| Browser | Firefox `userChrome.css` / `userContent.css`: black UI, gold-underlined selected tab, square corners (websites untouched) |

## Install

```sh
git clone https://github.com/TukeCS/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh            # installs packages, then links configs
./install.sh --no-pkgs  # only link configs
```

Existing files are moved to `~/.dotfiles-backup/<date>/` before being replaced.
The configs are symlinks into this repo, so edits you make show up in `git status`.

Ly: its files are copied to `/etc/ly/` with sudo (the old ones are kept as `.bak`), since Ly runs as root.
The background is made from `~/Pictures/Wallpapers/wallpaper.jpg` by `system/ly/make-ly-art.py`: it picks 16 colours
from the wallpaper (the most a TTY can show) and draws it with half blocks. Change the wallpaper, then rerun `./install.sh --no-pkgs`.
To make Ly your login screen: `sudo systemctl disable getty@tty2 && sudo systemctl enable ly@tty2`.

Neovim: plugins install themselves on first launch. Plugins you only want on one machine can go in
`~/.config/nvim/lua/local_plugins.lua` (a Lua file returning a list of lazy.nvim specs); it is not part of the repo.
LSP servers come from pacman: `rust-analyzer zls pyright ruff clang` (clang gives clangd and clang-tidy). The debugger uses `lldb-dap` from `lldb`.

Firefox: the theme is linked into your default profile; restart Firefox to load it.

Wallpaper is not included: put any image at `~/Pictures/Wallpapers/wallpaper.jpg`.

## Keys

| Key | Action |
|---|---|
| `Super + R` | app launcher (rofi) |
| `Super + L` | lock screen |
| `Print` | screenshot of the whole screen |
| `Super + Print` | screenshot of a selected area |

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
