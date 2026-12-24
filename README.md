# dotsu (ドツ)

A minimal dotfiles configuration for Arch Linux based on Hyprland.

## Architecture

This project uses a `root` + `user` architecture:

- `root`: Default configurations for the system.
- `user`: Personal overrides and custom scripts.

## Stack

| Category         | Component                                                                                   |
| :--------------- | :------------------------------------------------------------------------------------------ |
| **Compositor**   | [Hyprland](https://hypr.land)                                                               |
| **Terminal**     | [foot](https://codeberg.org/dnkl/foot)                                                      |
| **Ecosystem**    | `hypr*` (cursor, launcher, paper, picker, polkitagent, shutdown)                            |
| **File Manager** | [Yazi](https://github.com/sxyazi/yazi)                                                      |
| **Notification** | [fnott](https://codeberg.org/dnkl/fnott)                                                    |
| **Tools**        | `brightnessctl`, `grim`, `playerctl`, `slurp`, `wl-clipboard`, `xdg-desktop-portal-*`       |
| **Font**         | [JetBrains Mono Nerd Font](https://www.nerdfonts.com), `noto-fonts-cjk`, `noto-fonts-emoji` |

## Installation

### Phase 1: Base System

1. Boot the latest Arch Linux ISO and run `archinstall`.
2. Use these specific settings for maximum compatibility:
   - **Disk configuration:** Create a `fat32` partition for `/boot` and an `ext4` or `btrfs` partition for `/`.
   - **Bootloader:** `systemd-boot`.
   - **Authentication:** Create a user and give it sudo privileges.
   - **Profile:** `minimal`.
   - **Applications:** Enable Bluetooth and select `pipewire` for Audio.
   - **Network configuration:** Select `Copy ISO network configuration to installation`.
   - **Additional packages:** `git`, `iwd`, and your specific GPU drivers (e.g., `nvidia-open`).
   - **Timezone:** Set your local timezone.
3. Complete the installation and reboot.

### Phase 2: Installation

1. Login to the TTY and clone this repository:

   ```bash
   git clone https://github.com/rukipsi/dotsu.git ~/.config/dotsu
   ```

2. Run the installer and confirm the prompt to configure the user environment:

   ```bash
   cd ~/.config/dotsu/root
   ./install.sh
   ```

3. Reboot into Hyprland:

   ```bash
   sudo reboot
   ```

### Phase 3: Customization

1. Edit package lists and assets in `user/`:
   - `user/packages/pkglist.txt` & `aur-pkglist.txt`: Pacman and AUR package lists.
   - `user/.config/wallpapers/`: Personal wallpaper files.

2. Apply your user configuration (if skipped in Phase 2):

   ```bash
   cd ~/.config/dotsu/user
   ./install.sh
   ```

3. Edit the generated configs in `user/`:
   - `user/.config/bash/.bash_profile`: Toolchain and runtime environment.
   - `user/.config/bash/.bashrc`: Shell options and aliases.
   - `user/.config/fnott/fnott.ini`: Notification styling and timeouts.
   - `user/.config/foot/foot.ini`: Terminal styling and font sizing.
   - `user/.config/hypr/hyprland.lua`: Keybinds, monitors, and autostart.
   - `user/.config/hypr/hyprpaper.conf`: Wallpaper settings.

4. Run optional setup components from `~/.config/dotsu/user/setup/`:
   - `anime/install.sh`: Anime streaming and torrent stack.
   - `backup/install.sh`: Automated backup daemon and udev rules.
   - `git/install.sh`: Global Git profile, SSH key, and commit hooks.
   - `ime/install.sh`: Japanese Fcitx5 Mozc input method.
   - `keyring/install.sh`: GNOME Keyring and PAM login integration.
   - `trash/install.sh`: Bash standard trash utilities.
   - `wireplumber/install.sh`: WirePlumber Bluetooth headset autoswitch fix.
   - `vpn/install.sh`: Tailscale exit-node VPN client and toggle.
   - `xdg/install.sh`: XDG environment and user directories.
   - `zram/install.sh`: Compressed ZRAM swap generator.

## Specifications

This project follows strict standards to ensure maintainability and clarity:

- **[Semantic Versioning](https://semver.org/spec/v2.0.0.html):** A simple set of rules and requirements that dictate how version numbers are assigned and incremented.
- **[Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0):** A specification for adding human and machine readable meaning to commit messages.
- **[komento (コメント)](https://github.com/rukipsi/komento):** A minimal standard for internal code comments.

## Contributing

1. Create a new branch `feature/[name]` or `bug/[name]`.
2. Follow the [specifications](#specifications) for all changes.
3. Create a pull request.
4. Become a legend.

## License

This project is licensed under the [MIT](LICENSE) license.

## Legends (Contributors)

- [@rukipsi](https://github.com/rukipsi)
