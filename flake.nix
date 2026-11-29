{
  description = "Standalone Home Manager config (non-NixOS Linux)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Only used for its patched qt6ct overlay (see overlays below)
    ilya-fedin = {
      url = "github:ilya-fedin/nur-repository";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dfiles = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wlctl.url = "github:aashish-thapa/wlctl";

    dvr-patched = {
      url = "git+https://git.sljusard.com/sljusard/dvr-patched-flake.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hypr-kdeconnect-fix = {
      url = "github:boscovn/hypr-kdeconnect-fix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-stable, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      username = "furrociuos";

      # Where this repo is cloned. dotfiles/ is symlinked from here so edits
      # apply live without a rebuild. If you clone elsewhere, change this AND
      # the `~/home-manager-config` paths in the hypr/mango/umbriel bind files.
      repoPath = "/home/${username}/home-manager-config";

      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          permittedInsecurePackages = [ "pnpm-9.15.9" ];
        };
        overlays = [
          # patched qt6ct (what ilya-fedin's NixOS qt6ct module applies)
          (import "${inputs.ilya-fedin}/overlays/qt6ct")
        ];
      };

      stable = import nixpkgs-stable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs stable username repoPath; };
        modules = [ ./home.nix ];
      };
    };
}
