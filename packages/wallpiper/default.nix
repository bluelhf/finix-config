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

  libvpx9 = pkgs.callPackage ./libvpx9.nix { };
  libvpx9_32 = pkgs.pkgsi686Linux.callPackage ./libvpx9.nix { };
  protonCachyos = pkgs.proton-cachyos-bin.steamcompattool;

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
      description = "Compositor portal.";
    };

    steamRun = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default =
        (pkgs.steam.override {
          privateTmp = false;
          extraLibraries = p: lib.optionals p.stdenv.hostPlatform.is64bit [ p.ffmpeg_4.lib ];
        }).run;
      description = "Steam FHS runner package.";
    };

    steamRoot = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Steam library root directory.";
    };

    steamClientRoot = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Steam client installation directory.";
    };

    protonBin = lib.mkOption {
      type = lib.types.str;
      default = "${protonCachyos}/proton";
      description = "Proton executable path.";
    };

    wineDlls = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.callPackage ./wine-dlls.nix { };
      description = "Patched Wine PE DLL package.";
    };

    fhsLibDirs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "/usr/lib64"
        "${libvpx9}/lib"
        "${libvpx9_32}/lib"
      ];
      description = "FHS library directory list.";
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
      WALLPIPER_STEAM_CLIENT_PATH = config.steamClientRoot;
      WALLPIPER_PROTON_BIN = config.protonBin;
    };

    suffixVar =
      lib.optional (config.wineDlls != null) [
        "WALLPIPER_WINE_DLL_DIR"
        ":"
        "${config.wineDlls}/lib/wine/x86_64-windows"
      ]
      ++ lib.optional (config.fhsLibDirs != [ ]) [
        "LD_LIBRARY_PATH"
        ":"
        (lib.concatStringsSep ":" config.fhsLibDirs)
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
