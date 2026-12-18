{ config, lib, pkgs, modules, inputs, ... }:

let
  screenLock = config.local.screenLock;
  bwrapGlib = pkgs.callPackage ../packages/bwrap-glib.nix { inherit inputs; };
  portalGtk = bwrapGlib {
    package = pkgs.xdg-desktop-portal-gtk;
    exePath = "libexec/xdg-desktop-portal-gtk";
    binDir = "libexec";
    binName = "xdg-desktop-portal-gtk";
    filesToPatch = [ "share/dbus-1/services/org.freedesktop.impl.portal.desktop.gtk.service" ];
  };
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

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  environment.systemPackages = [ pkgs.xwayland pkgs.xdg-utils ];

  xdg.portal = {
    enable = true;
    portals = [
      pkgs.xdg-desktop-portal-hyprland
      portalGtk
    ];
  };

  xdg.icons.enable = true;
  environment.pathsToLink = [ "/share/applications" "/share/color-schemes" ];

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
