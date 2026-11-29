{ config, pkgs, inputs, username, ... }:

{
  home.username = username;
  home.homeDirectory = "/home/${username}";

  home.stateVersion = "26.05"; # Please read the comment before changing.

  programs.home-manager.enable = true;

  # Home Manager master is tracked against nixpkgs-unstable, so the release
  # labels don't always match; silence the mismatch warning.
  home.enableNixpkgsReleaseCheck = false;

  # Non-NixOS integration: puts Nix profile dirs on XDG_DATA_DIRS (so desktop
  # entries/icons are found) and enables Home Manager's GPU driver support.
  targets.genericLinux.enable = true;

  # GPU drivers for Nix-installed apps (kitty, games, OBS, browsers, ...).
  # On an Nvidia host, uncomment and set the EXACT driver version installed on
  # the host (check `nvidia-smi`) plus its hash:
  #   nix store prefetch-file https://download.nvidia.com/XFree86/Linux-x86_64/<ver>/NVIDIA-Linux-x86_64-<ver>.run
  # Then run the one-time setup command that `home-manager switch` prints.
  # targets.genericLinux.gpu.nvidia = {
  #   enable = true;
  #   version = "000.00.00";
  #   sha256 = "sha256-AAAA...";
  # };

  nix = {
    package = pkgs.nix;
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      warn-dirty = false;
    };
    gc = {
      automatic = true;
      options = "--delete-older-than 14d";
    };
  };

  imports = [
    ./modules/programs
    ./modules/gtk.nix
    ./modules/qt.nix
    ./modules/dconf.nix
    ./modules/environment.nix
    ./modules/portals.nix
    ./modules/defaults.nix
    ./modules/scripts.nix

  # DOTS
    ./dotfiles/dotfiles.nix
  ];
}
