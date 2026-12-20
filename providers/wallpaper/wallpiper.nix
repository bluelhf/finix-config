{ config, lib, pkgs, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  cfg = config.local.wallpaper;
  wp = cfg.wallpiper;
  portal = config.local.compositor.name;
  steamRun = config.local.steam.run;

  wallpiper = (wlib.wrapModule ../../packages/wallpiper).wrap {
    inherit pkgs portal steamRun;
    steamRoot = wp.steamRoot;
    protonBin = wp.protonBin;
  };

  supportedPortals = [ "hyprland" "sway" "cosmic" "i3" ];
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
