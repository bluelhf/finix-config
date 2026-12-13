{ config, lib, modules, ... }:

let
  sleepMode = config.local.power.sleepMode;
in
{
  imports = [ modules.tlp ];

  services.tlp = {
    enable = true;
    settings = {
      MEM_SLEEP_ON_AC = lib.mkDefault sleepMode;
      MEM_SLEEP_ON_BAT = lib.mkDefault sleepMode;
    };
  };
}
