{ config, lib, pkgs, modules, ... }:

{
  imports = with modules; [
    sysklogd
    polkit
    bash
    sessiond-power
  ];

  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

  finit.runlevel = 3;

  programs = {
    bash.enable = true;
  };

  services = {
    sysklogd.enable = true;
    polkit.enable = true;
    dbus.enable = true;
    udev.enable = true;
    sessiond.enable = true;
    sessiond-power.enable = true;
  };

  local.capabilities = {
    exclusive = [
      "device-manager"
      "session-manager"
      "authorisation"
    ];
    providers = {
      udev = {
        enable = config.services.udev.enable;
        provides = [ "device-manager" ];
      };
      sessiond = {
        enable = config.services.sessiond.enable;
        provides = [ "session-manager" ];
      };
      polkit = {
        enable = config.services.polkit.enable;
        provides = [ "authorisation" ];
      };
    };
  };
}
