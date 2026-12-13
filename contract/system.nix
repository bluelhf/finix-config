{ lib, ... }:

{
  options.local.host = {
    keyboardLayout = lib.mkOption {
      type = lib.types.str;
      default = "fi";
      example = "us";
      description = "XKB layout of the keyboard for this host";
    };

    session.requiredCapabilities = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Capabilities that interactive user sessions on this host must provide";
    };
  };
}
