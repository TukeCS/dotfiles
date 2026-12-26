# Setup

1. Install Gentoo from the handbook with the **systemd** stage3 (not "desktop"), including `sys-kernel/linux-firmware`.
2. As root:
   ```sh
   eselect profile set default/linux/amd64/23.0/systemd
   ./packages.sh                      # --pretend to only look
   systemctl enable NetworkManager bluetooth power-profiles-daemon asusd supergfxd
   gpasswd -a tuke plugdev            # lets you add Wi-Fi networks without root
   ```
3. As your user: open Firefox once, run `./link.sh`, then reboot.
4. Zed is the official build, in `~/.local`: https://zed.dev/docs/linux

`portage/world` is the package list. Hypr* comes from the `hyproverlay` overlay; brightnessctl, the font and the
cursor from GURU; the two ASUS tools from FireBurn, where everything else is masked.
