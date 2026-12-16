{ pkgs, inputs, ... }:

let
  ini = pkgs.formats.ini { };
  bwrapGlib = pkgs.callPackage ../../../packages/bwrap-glib.nix { inherit inputs; };

  gnomeSystemMonitor = bwrapGlib {
    package = pkgs.gnome-system-monitor;
    filesToPatch = [ "share/applications/org.gnome.SystemMonitor.desktop" ];
  };
in
{
  user = {
    packages = [
      gnomeSystemMonitor
      pkgs.adwaita-icon-theme
      pkgs.gnome-themes-extra
      pkgs.adwaita-qt
      pkgs.adwaita-qt6
      pkgs.qadwaitadecorations
      pkgs.qadwaitadecorations-qt6
    ];

    glibKeyfile = ''
      [org/gnome/desktop/interface]
      color-scheme='prefer-dark'
      gtk-theme='Adwaita-dark'
    '';

    xdgConfigFiles = {
      "gtk-3.0/settings.ini".source = ini.generate "gtk3-settings.ini" {
        Settings = {
          gtk-theme-name = "Adwaita-dark";
          gtk-icon-theme-name = "Adwaita";
          gtk-application-prefer-dark-theme = true;
        };
      };
      "gtk-4.0/settings.ini".source = ini.generate "gtk4-settings.ini" {
        Settings = {
          gtk-icon-theme-name = "Adwaita";
          gtk-application-prefer-dark-theme = true;
        };
      };
    };

    sessionVariables = {
      QT_QPA_PLATFORMTHEME = "adwaita";
      QT_STYLE_OVERRIDE = "adwaita-dark";
    };
  };
}
