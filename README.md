# home-manager-config

Standalone [Home Manager](https://github.com/nix-community/home-manager) flake
for non-NixOS Linux. Derived from the user-level half of `nixos-config`
(`home.nix`, `modules/`, `dotfiles/`); everything system-level is left to the
host distro.

## First-time setup

1. Install Nix (multi-user) with flakes enabled.
2. Clone this repo to `~/home-manager-config` (the path is set in `flake.nix`
   as `repoPath`; the hypr/mango/umbriel bind files also reference it).
3. Activate:
   ```sh
   git -C ~/home-manager-config add -A   # flakes only see tracked files
   nix run github:nix-community/home-manager -- switch \
     --flake ~/home-manager-config#furrociuos -b backup
   ```
   The first switch may print a one-time `sudo` command that sets up GPU
   drivers (`targets.genericLinux.gpu`). Run it, then log out and back in.
4. After that, use `rebuild` (switch) and `upgrade` (update inputs + switch).

`flake.lock` was pruned from the NixOS repo's lock, so package versions match
what the NixOS machine was running.

## Nvidia hosts

In `home.nix`, uncomment `targets.genericLinux.gpu.nvidia` and set the exact
driver version from the host plus its hash (instructions in the comment). The
version must match the host driver or Nix-installed GL apps will fail.

## What the host distro must provide

Not handled here (these were NixOS system options):

- Hyprland (+ UWSM if used), login manager, polkit agent
- GPU drivers, PipeWire/WirePlumber, NetworkManager, BlueZ
- `xdg-desktop-portal` and `xdg-desktop-portal-hyprland`
- gvfs, udisks2, upower, gnome-keyring, CUPS/SANE, avahi
- Steam, gamescope, gamemode (daemon; `dotfiles/config/gamemode.ini` is picked up)
- Flatpak, Waydroid, distrobox, appimage binfmt
- udev rules for game controllers and the two custom USB rules from
  `system/services.nix` of the NixOS repo
- Make fish your login shell: `chsh -s "$(command -v fish)"` (fish must be listed
  in `/etc/shells`; installing fish from the distro is simplest)

## Not carried over

`configuration.nix`, `system/`, the Hyprland plugin module (plugin version must
match the host's Hyprland), the unused nautilus module, and the flake inputs
chaotic, hyprland, hyprland-plugins, sysc-greet, bootvine, gamepad-osk.

## Check before relying on it

- `modules/portals.nix`: Home Manager sets `NIX_XDG_DESKTOP_PORTAL_DIR`, which a
  distro-packaged `xdg-desktop-portal` ignores. If file pickers or screen
  sharing misbehave, comment this import out in `home.nix`.
- Machine-specific values copied as-is: `WAYLANDDRV_PRIMARY_MONITOR=HDMI-A-2`
  (`modules/environment.nix`), monitor configs under `dotfiles/config/`.
- Hardcoded `/home/furrociuos` remains in `hypr/config/env.lua`,
  `hypr/config/global.lua`, `fish/config.fish` and `fish_variables`.
- `matugen/scripts/privileged.sh` puts `/run/current-system/sw/bin` on PATH;
  harmless off NixOS but irrelevant.
- `obs.nix` builds OBS with CUDA, which is a large build without a cache.
