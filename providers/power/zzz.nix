{ config, lib, modules, ... }:

let
  cfg = config.local.power;
in
{
  imports = with modules; [
    acpid
    zzz
  ];

  options.local.power.backend = lib.mkOption {
    type = lib.types.enum [ "zzz" ];
  };

  config = lib.mkMerge [
    {
      local.power.backend = lib.mkDefault "zzz";
    }

    (lib.mkIf (cfg.backend == "zzz") {
      local.capabilities.providers.zzz = {
        enable = true;
        provides = [ "power-manager" ];
      };

      programs.zzz.enable = true;

      local.power.suspendCommand = "${lib.getExe config.programs.zzz.package} -z";

      boot.kernelParams = [ "mem_sleep_default=${cfg.sleepMode}" ];

      services.acpid = lib.mkIf (cfg.powerButtonAction == "suspend") {
        enable = true;
        handlers.power-button = {
          event = "button/power.*";
          action = cfg.suspendCommand;
        };
      };
    })
  ];
}
