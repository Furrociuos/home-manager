{ config, pkgs, inputs, ... }:

{
    home.packages = with pkgs; [
      kdePackages.qt6ct
      kdePackages.plasma-workspace
      adwaita-qt
      adwaita-qt6
    ];
    
    qt = {
      # On NixOS this came from system/qt.nix (qt.enable + qt5ct platform theme)
      enable = true;
      platformTheme.name = "qtct";

      qt6ctSettings = {
        Appearance = {
            color_scheme_path = "${config.home.homeDirectory}/.config/qt6ct/colors/noctalia.conf";
            custom_palette = true;
            icon_theme = config.gtk.iconTheme.name;
            standard_dialogs = "gtk3";
            style = "Fusion";
          };
          
        Fonts = {
            fixed = "\"Fira Sans,12\"";
            general = "\"Fira Sans,12\"";
          };
        };

      kde.settings.kdeglobals = {
        General.TerminalApplication = "kitty";
        };
      };
  }
