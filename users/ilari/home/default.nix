{ lib, osConfig, ... }:

{
  imports = [
    ../../../contract/capabilities.nix
    ../../../contract/display-session.nix
    ../../../contract/browser.nix
    ../../../contract/music-player.nix
    ../../../contract/home.nix

    ../../../providers/display-session/flock.nix
    ../../../providers/browser/firefox.nix
    ../../../providers/music-player/supersonic.nix
    ./shell.nix
    ./terminal.nix
    ./browser.nix
    ./music.nix
    ./chat.nix
    ./dev
    ./games
    ./hyprland.nix
    ./launcher.nix
    ./locker.nix
    ./nm-applet.nix
    ./screenshot.nix
    ./switcher.nix
    ./theme.nix
    ./wallpaper.nix
    ./waybar.nix
    ./nix-tools.nix
  ];

  home.username = "ilari";
  home.homeDirectory = "/home/ilari";
  home.stateVersion = "24.11";

  xdg.enable = true;

  local.capabilities.required =
    lib.attrByPath [ "local" "host" "session" "requiredCapabilities" ] [ ] osConfig;
}
