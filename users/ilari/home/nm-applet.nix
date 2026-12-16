{ config, lib, pkgs, inputs, ... }:

let
  enabled = config.local.displaySession.services.nm-applet.enable;
  bwrapGlib = pkgs.callPackage ../../../packages/bwrap-glib.nix { inherit inputs; };
  networkmanagerapplet = bwrapGlib {
    package = pkgs.callPackage ../../../packages/networkmanagerapplet.nix { };
  };
in
{
  local.displaySession.services.nm-applet = {
    enable = lib.mkDefault true;
    command = lib.getExe networkmanagerapplet;
  };

  user.glibKeyfile = lib.mkIf enabled ''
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
