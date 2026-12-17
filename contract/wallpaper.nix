{ config, lib, ... }:

let
  cfg = config.local.wallpaper;
in
{
  options.local.wallpaper = {
    backend = lib.mkOption {
      type = lib.types.enum [ "none" ];
      default = "none";
      description = "Selected backend implementing the wallpaper role";
    };

    image = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Static wallpaper image path";
    };

    mode = lib.mkOption {
      type = lib.types.enum [ "fill" "fit" "stretch" "center" "tile" ];
      default = "fill";
      description = "Static wallpaper scaling mode";
    };

    supportedFeatures = {
      staticImage = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend renders static image files";
      };

      wallpaperEngine = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend runs Wallpaper Engine";
      };
    };
  };

  config = {
    local.capabilities.exclusive = [ "wallpaper" ];

    assertions = [
      {
        assertion = cfg.backend == "none" || lib.elem "wallpaper" config.local.capabilities.provided;
        message = "wallpaper: backend '${cfg.backend}' did not register the 'wallpaper' capability";
      }
    ];
  };
}
