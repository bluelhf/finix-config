{ config, lib, pkgs, ... }:

let
  enabled = config.local.displaySession.services.nm-applet.enable;
  networkmanagerapplet = pkgs.callPackage ../../../packages/networkmanagerapplet.nix { };
in
{
  local.displaySession.services.nm-applet = {
    enable = lib.mkDefault true;
    command = lib.getExe networkmanagerapplet;
  };

  xdg.configFile."glib-2.0/settings/keyfile".text = lib.mkIf enabled ''
    [org/gnome/nm-applet]
    show-applet=false
  '';

  local.capabilities = {
    exclusive = [
      "nm-secret-agent"
    ];

    providers.nm-applet = {
      enable = enabled;
      provides = [
        "nm-secret-agent"
      ];
    };
  };
}
