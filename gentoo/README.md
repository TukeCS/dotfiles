# Gentoo: Hyprland and nothing else

Same look and keys as before, only what the Hyprland config uses. Tested by resolving `portage/world` in a
systemd stage3 (2026-12-20): Hyprland 0.57.2, 289 packages with dependencies, no Qt/KDE/LLVM. Not test-built.

1. Install Gentoo from the handbook with the **systemd** stage3 (not "desktop"). Include `sys-kernel/linux-firmware`:
   the Realtek Wi-Fi and the AMD graphics need it.
2. As root:
   ```sh
   eselect profile set default/linux/amd64/23.0/systemd
   ./packages.sh                      # --pretend to only look
   systemctl enable --now NetworkManager
   gpasswd -a tuke plugdev            # lets you add Wi-Fi networks without root
   ```
3. As tuke: `./link.sh`, log in again on a TTY, run `start-hyprland`.

Gone on purpose: btop, Dolphin (`Super+E`), dunst, polkit popups, hyprshutdown, bluetui, hyprpwcenter, Ly, Qt themes,
and the tray / GPU mode / fan / Bluetooth parts of Waybar. The original configs are still in `../config`.

`portage/world` is the package list. Hyprland comes from the `hyproverlay` overlay, brightnessctl, the font and
the cursor from GURU.
