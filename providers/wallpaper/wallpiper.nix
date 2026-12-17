{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.wallpaper;
  wp = cfg.wallpiper;
  wlib = inputs.nix-wrapper-modules.lib;
  portal = config.local.compositor.name;
  steamRun = config.local.steam.run;

  wallpiperPkg = pkgs.callPackage ../../packages/wallpiper.nix { };

  commonEnv =
    {
      WALLPIPER_PORTAL = portal;
    }
    // lib.optionalAttrs (wp.protonBin != null) {
      WALLPIPER_PROTON_BIN = wp.protonBin;
    }
    // lib.optionalAttrs (wp.steamRoot != null) {
      WALLPIPER_STEAM_ROOT = wp.steamRoot;
    };

  tempDirSetup = ''
    export WALLPIPER_TEMP_DIR="''${WALLPIPER_TEMP_DIR:-''${XDG_RUNTIME_DIR:-/tmp}/wallpiper}"
  '';

  runInSteam =
    cmd:
    if steamRun != null then
      "exec ${lib.getExe steamRun} ${cmd}"
    else
      "exec ${cmd}";

  wallpiper =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = wallpiperPkg;
        exePath = "lib/wallpiper/wallpiperd";
        binName = "wallpiperd";
        env = commonEnv;
        runShell = [ tempDirSetup ];
        argv0type = runInSteam;
        wrapperVariants.wallpiperctl = {
          mirror = false;
          exePath = "lib/wallpiper/wallpiperctl";
          binName = "wallpiperctl";
          env = commonEnv;
          runShell = [ tempDirSetup ];
          argv0type = runInSteam;
        };
      };
    }).config.wrap { inherit pkgs; };

  supportedPortals = [ "hyprland" ];
in
{
  options.local.wallpaper = {
    backend = lib.mkOption {
      type = lib.types.enum [ "wallpiper" ];
    };

    wallpiper = {
      steamRoot = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Override Steam library root (WALLPIPER_STEAM_ROOT)";
      };

      protonBin = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Override Proton binary path (WALLPIPER_PROTON_BIN)";
      };
    };
  };

  config = lib.mkIf (cfg.backend == "wallpiper") {
    local.wallpaper.supportedFeatures.wallpaperEngine = true;

    assertions = [
      {
        assertion = portal != null && lib.elem portal supportedPortals;
        message = "wallpaper(wallpiper): unsupported compositor '${toString portal}' (supported: ${lib.concatStringsSep ", " supportedPortals})";
      }
      {
        assertion = steamRun != null;
        message = "wallpaper(wallpiper): requires local.steam.run (Steam FHS environment) for Proton";
      }
    ];

    user.packages = [ wallpiper ];

    local.displaySession.services.wallpiper = {
      enable = lib.mkDefault true;
      command = lib.getExe wallpiper;
      restart = "on-failure";
    };

    local.capabilities.providers.wallpiper = {
      enable = config.local.displaySession.services.wallpiper.enable;
      provides = [ "wallpaper" ];
    };
  };
}
