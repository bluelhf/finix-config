{ config, lib, ... }:

let
  cfg = config.local.screenLock;
in
{
  options.local.screenLock = {
    pamService = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "PAM service name exposed by the host for screen lockers";
    };

    pamAuthBefore = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "PAM auth directives prepended to the screen locker's PAM service";
    };
  };

  config.assertions = [
    {
      assertion = cfg.pamAuthBefore == "" || cfg.pamService != null;
      message = "screenLock: pamAuthBefore is configured, but local.screenLock.pamService is null";
    }
  ];
}
