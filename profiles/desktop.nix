{ config, lib, pkgs, modules, ... }:

let
  screenLock = config.local.screenLock;
in
{
  imports = [
    modules.hyprland
    modules.hyprlock
  ];

  local.capabilities.required = [ "seat-manager" ];

  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;

  local.screenLock.pamService = lib.mkDefault "hyprlock";

  security.pam.services = lib.mkIf (screenLock.pamService != null && screenLock.pamAuthBefore != "") {
    ${screenLock.pamService}.text = lib.mkBefore screenLock.pamAuthBefore;
  };

  hardware.graphics.enable = true;

  environment.systemPackages = [ pkgs.xwayland pkgs.xdg-utils ];

  xdg.portal = {
    enable = true;
    portals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
  };

  xdg.icons.enable = true;
  environment.pathsToLink = [ "/share/applications" ];

  # not used by hyprland but nice to have
  environment.variables = lib.mkMerge [
    {
      NIX_XDG_DESKTOP_PORTAL_DIR = "/run/current-system/sw/share/xdg-desktop-portal/portals";
    }
    config.local.host.display.environment
    (lib.mkIf config.local.host.display.softwareCursor {
      WLR_NO_HARDWARE_CURSORS = "1";
    })
  ];
}
