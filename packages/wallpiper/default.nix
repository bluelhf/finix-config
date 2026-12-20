{
  config,
  lib,
  pkgs,
  wlib,
  ...
}:

let
  runInSteam =
    cmd:
    if config.steamRun != null then
      "exec ${lib.getExe config.steamRun} ${cmd}"
    else
      "exec ${cmd}";

  tempDirSetup = ''
    export WALLPIPER_TEMP_DIR="''${WALLPIPER_TEMP_DIR:-''${XDG_RUNTIME_DIR:-/tmp}/wallpiper}"
  '';
in
{
  imports = [ wlib.modules.default ];

  options = {
    portal = lib.mkOption {
      type = lib.types.enum [
        "hyprland"
        "sway"
        "cosmic"
        "i3"
      ];
      description = "Compositor portal to build and default WALLPIPER_PORTAL to.";
    };

    steamRun = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default =
        (pkgs.steam.override {
          privateTmp = false;
          extraLibraries = p: lib.optionals p.stdenv.hostPlatform.is64bit [ p.ffmpeg_4.lib ];
        }).run;
      description = "Steam FHS runner used to execute wallpiperd/wallpiperctl, or null to run directly.";
    };

    steamRoot = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Default Steam library root";
    };

    protonBin = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Default Proton binary path";
    };

    wineDlls = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.callPackage ./wine-dlls.nix { };
      description = "Patched Wine PE DLLs directory appended to WALLPIPER_WINE_DLL_DIR, or null to disable.";
    };
  };

  config = {
    package = lib.mkDefault (
      pkgs.callPackage ./unwrapped.nix {
        portals = [ config.portal ];
      }
    );

    exePath = "lib/wallpiper/wallpiperd";
    binName = "wallpiperd";

    envDefault = {
      WALLPIPER_PORTAL = config.portal;
      WALLPIPER_STEAM_ROOT = config.steamRoot;
      WALLPIPER_PROTON_BIN = config.protonBin;
    };

    suffixVar = lib.optional (config.wineDlls != null) [
      "WALLPIPER_WINE_DLL_DIR"
      ":"
      "${config.wineDlls}/lib/wine/x86_64-windows"
    ];

    runShell = [ tempDirSetup ];
    argv0type = runInSteam;

    wrapperVariants.wallpiperctl = {
      mirror = true;
      exePath = "lib/wallpiper/wallpiperctl";
      binName = "wallpiperctl";
      argv0type = runInSteam;
    };
  };
}
