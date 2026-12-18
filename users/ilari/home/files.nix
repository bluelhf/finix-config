{ pkgs, inputs, lib, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;

  dolphin =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = pkgs.kdePackages.dolphin;
        exePath = "bin/dolphin";
        binName = "dolphin";
        env = {
          # Use KDE platform theme so Dolphin reads kdeglobals (color scheme).
          # Overrides the session-wide QT_QPA_PLATFORMTHEME=adwaita.
          QT_QPA_PLATFORMTHEME = "kde";
          QT_STYLE_OVERRIDE = "breeze";
        };
        runShell = [
          # Add KDE platform theme + Breeze style plugins to Qt's search path.
          ''
            export QT_PLUGIN_PATH="${pkgs.kdePackages.plasma-integration}/lib/qt-6/plugins/platformthemes:${pkgs.kdePackages.breeze}/lib/qt-6/plugins/styles''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
          ''
        ];
      };
    }).config.wrap { inherit pkgs; };
in
{
  user = {
    packages = [
      dolphin
      pkgs.kdePackages.breeze # provides BreezeDark color scheme
    ];

    mimeApps = {
      "inode/directory" = [ "org.kde.dolphin.desktop" ];
    };

    xdgConfigFiles = {
      "kdeglobals".source = pkgs.writeText "kdeglobals" ''
        [ColorScheme]
        ColorScheme=BreezeDark
        Name=Breeze Dark
      '';
    };
  };
}
