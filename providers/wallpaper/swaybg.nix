{ config, lib, pkgs, ... }:

let
  cfg = config.local.wallpaper;
in
{
  options.local.wallpaper.backend = lib.mkOption {
    type = lib.types.enum [ "swaybg" ];
  };

  config = lib.mkMerge [
    {
      local.wallpaper.backend = lib.mkDefault "swaybg";
    }

    (lib.mkIf (cfg.backend == "swaybg") {
      local.wallpaper.supportedFeatures.staticImage = true;

      assertions = [
        {
          assertion = cfg.image != null;
          message = "wallpaper(swaybg): local.wallpaper.image must be set";
        }
      ];

      user.packages = [ pkgs.swaybg ];

      local.displaySession.services.swaybg = {
        enable = lib.mkDefault true;
        command = "${lib.getExe pkgs.swaybg} -i ${cfg.image} -m ${cfg.mode}";
      };

      local.capabilities.providers.swaybg = {
        enable = config.local.displaySession.services.swaybg.enable;
        provides = [ "wallpaper" ];
      };
    })
  ];
}
