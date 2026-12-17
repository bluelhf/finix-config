{ lib, ... }:

{
  options.local.office = {
    enable = lib.mkEnableOption "office suite";

    suite = lib.mkOption {
      type = lib.types.enum [ "libreoffice" ];
      default = "libreoffice";
      description = "Office suite backend to install when enabled";
    };
  };
}
