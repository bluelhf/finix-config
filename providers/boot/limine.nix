{ config, lib, modules, ... }:

let
  cfg = config.local.boot;
in
{
  imports = [ modules.limine ];

  options.local.boot.backend = lib.mkOption {
    type = lib.types.enum [ "limine" ];
  };

  config = lib.mkMerge [
    {
      local.boot.backend = lib.mkDefault "limine";
    }

    (lib.mkIf (cfg.backend == "limine") {
      local.boot.supportedFeatures = {
        menuEditToggle = true;
        maxGenerations = true;
      };

      programs.limine = {
        enable = true;
        inherit (cfg) maxGenerations;
        settings.editor_enabled = cfg.allowMenuEdit;
      };
    })
  ];
}
