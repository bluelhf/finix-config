{ config, lib, ... }:

{
  imports = [ ./nvidia.nix ];

  hardware.nvidia = {
    package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.legacy_580;
    kernelModule = lib.mkDefault "closed";
    gsp.enable = lib.mkDefault false;
  };

  local.host.display.softwareCursor = lib.mkDefault true;
}
