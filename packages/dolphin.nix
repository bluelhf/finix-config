{
  pkgs,
  inputs,
  lib,
}:

# Standalone Dolphin wrapper with dark theme (Breeze Dark) pre-configured.
#
# Fixes three issues for running Dolphin outside a full Plasma session:
# 1. QT_QPA_PLATFORMTHEME=kde — session default is often "adwaita" or unset,
#    which prevents Dolphin from reading KDE color schemes.
# 2. QT_PLUGIN_PATH — adds plasma-integration (KDE platform theme plugin)
#    and breeze (Breeze style plugin) to Qt's plugin search path.
# 3. QT_STYLE_OVERRIDE is unset — a session-wide override (e.g. adwaita-dark)
#    forces the style's default palette, ignoring the KDE color scheme.
#
# Config files (kdeglobals, dolphinrc) are bundled and prepended to
# XDG_CONFIG_DIRS at runtime. The user's ~/.config/ always takes precedence,
# so this is non-invasive — it only provides defaults.
#
# KDE bug 513322: Dolphin reads its view color scheme from [UiSettings] in
# dolphinrc, not from the global kdeglobals. Without it, the file view falls
# back to Breeze light while the chrome follows the global scheme.

let
  wlib = inputs.nix-wrapper-modules.lib;

  configDir = pkgs.linkFarm "dolphin-theme-config" [
    {
      name = "kdeglobals";
      path = pkgs.writeText "kdeglobals" ''
        [General]
        ColorScheme=BreezeDark

        [KDE]
        widgetStyle=Breeze
      '';
    }
    {
      name = "dolphinrc";
      path = pkgs.writeText "dolphinrc" ''
        [UiSettings]
        ColorScheme=BreezeDark
      '';
    }
  ];
in
(wlib.evalModule {
  imports = [ wlib.modules.default ];
  config = {
    package = pkgs.kdePackages.dolphin;
    exePath = "bin/dolphin";
    binName = "dolphin";
    env = {
      QT_QPA_PLATFORMTHEME = "kde";
    };
    runShell = [
      # Qt plugin paths: plasma-integration provides KDEPlasmaPlatformTheme6.so,
      # breeze provides the Breeze widget style. QT_PLUGIN_PATH entries point
      # to the plugins/ dir; Qt appends the plugin type subdir itself.
      ''
        export QT_PLUGIN_PATH="${pkgs.kdePackages.plasma-integration}/lib/qt-6/plugins:${pkgs.kdePackages.breeze}/lib/qt-6/plugins''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
      ''
      # Clear any session-wide style override so the KDE platform theme can
      # apply both the widget style and color scheme from kdeglobals.
      ''
        unset QT_STYLE_OVERRIDE
      ''
      # Prepend bundled config to XDG_CONFIG_DIRS. User's ~/.config/ always
      # takes precedence (XDG_CONFIG_HOME > XDG_CONFIG_DIRS).
      ''
        export XDG_CONFIG_DIRS="${configDir}''${XDG_CONFIG_DIRS:+:$XDG_CONFIG_DIRS}"
      ''
      # Ensure Breeze color schemes are findable via XDG_DATA_DIRS.
      ''
        export XDG_DATA_DIRS="${pkgs.kdePackages.breeze}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
      ''
    ];
  };
}).config.wrap { inherit pkgs; }
