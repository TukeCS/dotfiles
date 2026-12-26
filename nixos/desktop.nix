# Everything the dotfiles need on NixOS (replaces the pacman/AUR lists in install.sh).
# nixos/setup.sh copies this to /etc/nixos/desktop.nix and imports it from configuration.nix.
{ pkgs, ... }:

{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;      # also sets up PAM, without it the lock screen can't unlock

  systemd.packages = [ pkgs.hyprpolkitagent ];   # password popups, started from hyprland.lua

  hardware.bluetooth.enable = true;     # Waybar Bluetooth menu

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    adwaita-fonts
  ];

  # Qt apps (Dolphin) take their colours from qt6ct / qt5ct
  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  # Dolphin's "Open With" list outside KDE
  environment.etc."xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  # Dark apps and Bibata cursor
  programs.dconf = {
    enable = true;
    profiles.user.databases = [{
      settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          cursor-theme = "Bibata-Modern-Classic";
          icon-theme = "breeze-dark";
        };
      };
    }];
  };

  environment.systemPackages = with pkgs; [
    # desktop
    # (Hyprland's recommended programs: wiki "Must-have" and "Hypr Ecosystem")
    hyprlauncher hyprpaper hypridle hyprpolkitagent hyprshutdown hyprpwcenter
    hyprpicker hyprsunset hyprsysteminfo hyprland-guiutils hyprland-qt-support
    waybar dunst libnotify
    grim slurp wl-clipboard brightnessctl playerctl
    bluetui
    bibata-cursors
    kdePackages.breeze kdePackages.breeze-icons kdePackages.dolphin kdePackages.qtwayland libsForQt5.qtwayland
    qt6Packages.qt6ct libsForQt5.qt5ct

    # terminal
    kitty fastfetch btop delta less

    # used by the scripts (livewall, screenshot)
    python3 ffmpeg mpv

    # Neovim and its language servers
    neovim ripgrep fd tree-sitter
    zls pyright ruff clang-tools lldb
  ];
}
