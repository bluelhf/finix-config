{ config, lib, ... }:

let
  cfg = config.local.boot;
in
{
  options.local.boot = {
    backend = lib.mkOption {
      type = lib.types.enum [ "none" ];
      default = "none";
      description = "Selected bootloader backend";
    };

    allowMenuEdit = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether the boot menu may be edited interactively at boot";
    };

    maxGenerations = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
      description = "Maximum number of generations kept in the boot menu (null for unlimited)";
    };

    supportedFeatures = {
      menuEditToggle = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected bootloader supports disabling interactive menu editing";
      };

      maxGenerations = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected bootloader supports limiting boot menu generations";
      };
    };
  };

  config.assertions = [
    {
      assertion = cfg.allowMenuEdit || cfg.supportedFeatures.menuEditToggle;
      message = "boot: local.boot.allowMenuEdit is false, but backend '${cfg.backend}' does not support menuEditToggle";
    }
    {
      assertion = cfg.maxGenerations == null || cfg.supportedFeatures.maxGenerations;
      message = "boot: local.boot.maxGenerations is set, but backend '${cfg.backend}' does not support maxGenerations";
    }
  ];
}
