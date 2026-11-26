# Hyprland dotfiles and CachyOS bootstrap

Desktop configuration and environment restore tools for **CachyOS x86-64**, user **ashin**, home **/home/ashin**.

![CachyOS running Hyprland, with the Noctalia bar and Fastfetch in Kitty](docs/images/desktop.png)

This checkout combines `hypr-dots` and `cachyos-bootstrap`. The private
[`ashin-15/cachyos-settings`](https://github.com/ashin-15/cachyos-settings) repository
contains the reviewed personal configuration, theme assets, and custom executable
artifacts. The restore covers an allowlist of environment settings and excludes credentials.

| Path | Contents |
| --- | --- |
| [`config/`](config/) | Reference dotfiles for Hyprland, Noctalia, Kitty, Alacritty, and other desktop tools |
| [`stow/`](stow/) | Live Stow packages for the Audio Hub, Bar Lightning, and Lenovo Battery Noctalia plugins |
| [`bootstrap.sh`](bootstrap.sh) and [`manifests/`](manifests/) | Installer and package, tool, and service manifests |
| [`capture.sh`](capture.sh) | Refresh the inventories and private settings from the running environment |

The private overlay supplies the live configuration during a full restore. The Neovim
entry in `config/` is a legacy Git link and has no checkout mapping. The restore gets
Neovim configuration from the private overlay.

## Restore

Start from a fresh CachyOS installation with user `ashin`, internet access, and sudo.
Clone the combined repository at the path used by the Stow links, then run the bootstrap:

```bash
mkdir -p ~/Repos
git clone https://github.com/ashin-15/hypr-dots.git ~/Repos/hypr-dots
cd ~/Repos/hypr-dots
./bootstrap.sh --plan
./bootstrap.sh
```

Run the bootstrap as your user. `--plan` lets you inspect the restore before making system
changes. The standalone entry script also clones to `~/Repos/hypr-dots` when downloaded
outside the repository.
It requests sudo for system operations and prompts for GitHub login, AUR recipe review,
vendor installers, and Android licenses. `--accept-vendor-installers` skips only the
individual vendor script review prompts; other authentication/license prompts remain.

## Update an existing setup

Use the combined `~/Repos/hypr-dots` checkout for future captures. It stays at the
path used by existing Stow links. Reinstall the capture schedule from the combined
checkout so systemd uses its scripts:

```bash
cd ~/Repos/hypr-dots
python3 scripts/schedule.py --install
systemctl --user show cachyos-capture.service -p ExecStart
```

If your shell still has an old `update` alias, set `alias update='"$HOME/Repos/hypr-dots/capture.sh"'`
in `~/.zshrc`. Once `ExecStart` and your alias point into `hypr-dots`, the former
bootstrap checkout is optional. Keep `cachyos-settings` for capture and restore.

## Included

- Current versions of your explicit pacman/AUR packages and the dependencies required
  by current package metadata. The complete historical inventory is diagnostic.
- npm, Bun, uv, Cargo, Rust/Python toolchains, CLI installers, and source-backed tools.
- Android tooling, API targets 35/36, the current stable platform, and current stable
  build tools, NDK, and CMake. AI model weights are never downloaded.
- Hyprland Lua configuration; Noctalia TOML configuration, effective GUI overrides,
  plugins and palettes; wallpaper assets; terminal/editor/toolkit preferences.
- SDDM `star-rail`, including QML and its video background; required Qt packages.
- Plymouth splash selection and integration with the target's mkinitcpio setup.
- Manually installed fonts, icons, launchers, MIME settings, dconf, and user groups/shell.
- Captured enabled system/user services, sockets, paths and timers. camp-fi and
  no-mistakes are started after dependencies are installed; other enabled system units
  take effect on reboot. The Hermes gateway remains disabled.
- Device-specific workarounds are conditional on the captured hardware profile.

**Excluded:** Devin, GRUB appearance, OS installation/partitioning, machine/disk identity,
SSH/GPG keys, account tokens, browser profiles, application histories, model weights,
project contents, database contents, and container persistent data.

## Capture future changes

```bash
./capture.sh
```

This refreshes the inventories in this checkout and the local private overlay. Review
both Git diffs and `deployment.json` notes before committing or publishing changes.
Only explicit allowlisted paths are collected. Existing broken sources are reported
separately from missing required working sources.

### Automatic capture twice daily

Bootstrap installs and enables the user timer `cachyos-capture.timer`.

The timer runs at 9 AM and 9 PM in the system's local time. If a scheduled time is missed
while the user timer is inactive, systemd runs one catch-up capture when it starts again.
It does not wake the computer. A successful scheduled capture sends a desktop notification;
notification delivery requires a running desktop notification service. Captures with
unresolved required sources count as failures. A failed capture is attempted again at the
next scheduled time.

Captured changes remain local. Review, commit, and push both repositories yourself.
Inspect or stop the schedule with:

```bash
systemctl --user status cachyos-capture.timer
journalctl --user -u cachyos-capture.service
systemctl --user disable --now cachyos-capture.timer
```

The last successful capture timestamp is stored in
`~/.local/state/cachyos-bootstrap/capture.json`.

Large local executable artifacts use Git LFS. Keep LFS enabled in the private checkout.
The installer verifies every private file against its deployment checksum before applying it.

## Recovery and limits

See [RECOVERY.md](docs/RECOVERY.md) for configuration backups, rollback, credentials,
package changes, and troubleshooting, and [STATUS.md](docs/STATUS.md) for actual evidence.

No fresh-install recovery, greeter login, boot, or interactive desktop acceptance has
been established yet. A successful plan or source/lint check does not establish those outcomes.
