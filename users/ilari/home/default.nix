{ lib, osConfig, ... }:

{
  imports = [
    ../../../contract/capabilities.nix
    ../../../contract/display-session.nix
    ../../../contract/browser.nix
    ../../../contract/chat.nix
    ../../../contract/music-player.nix
    ../../../contract/wallpaper.nix
    ../../../contract/home.nix

    ../../../providers/display-session/flock.nix
    ../../../providers/browser/firefox.nix
    ../../../providers/secrets/gnome-keyring.nix
    ../../../providers/music-player/supersonic.nix
    ../../../providers/wallpaper/swaybg.nix
    ../../../providers/wallpaper/wallpiper.nix
    ./shell.nix
    ./terminal.nix
    ./browser.nix
    ./files.nix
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

  local.capabilities.required =
    lib.attrByPath [ "local" "host" "session" "requiredCapabilities" ] [ ] osConfig;
}
