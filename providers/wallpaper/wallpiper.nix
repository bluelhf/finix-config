{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.wallpaper;
  wp = cfg.wallpiper;
  wlib = inputs.nix-wrapper-modules.lib;
  portal = config.local.compositor.name;
  steamRun = config.local.steam.run;
  protonBin = config.local.steam.protonBin;

  wallpiperPkg = pkgs.callPackage ../../packages/wallpiper.nix { };

  commonEnv =
    {
      WALLPIPER_PORTAL = portal;
    }
    // lib.optionalAttrs (protonBin != null) {
      WALLPIPER_PROTON_BIN = protonBin;
    }
    // lib.optionalAttrs (wp.steamRoot != null) {
      WALLPIPER_STEAM_ROOT = wp.steamRoot;
    };

  tempDirSetup = ''
    export WALLPIPER_TEMP_DIR="''${WALLPIPER_TEMP_DIR:-''${XDG_RUNTIME_DIR:-/tmp}/wallpiper}"
  '';

  wallpiper =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = wallpiperPkg;
        exePath = "lib/wallpiper/wallpiperd";
        binName = "wallpiperd";
        env = commonEnv // {
          PROTON_ENABLE_WAYLAND = "1";
        };
        runShell = [ tempDirSetup ];
        argv0type =
          cmd:
          if steamRun != null then
            "exec ${lib.getExe steamRun} ${cmd}"
          else
            "exec ${cmd}";
        wrapperVariants.wallpiperctl = {
          mirror = false;
          exePath = "lib/wallpiper/wallpiperctl";
          binName = "wallpiperctl";
          env = commonEnv;
          runShell = [ tempDirSetup ];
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

    wallpiper.steamRoot = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Override Steam library root (WALLPIPER_STEAM_ROOT)";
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
