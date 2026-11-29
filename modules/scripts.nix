{ pkgs, username, repoPath, ... }:

# Home Manager equivalents of the NixOS `rebuild` / `upgrade` helper commands.
let
  rebuild = pkgs.writeShellScriptBin "rebuild" ''
    git -C ${repoPath} add -A
    home-manager switch --flake ${repoPath}#${username} -b backup "$@"
  '';
  upgrade = pkgs.writeShellScriptBin "upgrade" ''
    git -C ${repoPath} add -A
    nix flake update --flake ${repoPath}
    home-manager switch --flake ${repoPath}#${username} -b backup "$@"
    if command -v flatpak >/dev/null; then flatpak update -y; fi
    if command -v protonplus >/dev/null; then protonplus update all; fi
  '';
in
{
  home.packages = [
    rebuild
    upgrade
    pkgs.nix-output-monitor
    pkgs.fish  # login shell on the NixOS box; chsh to it manually (see README)
  ];
}
