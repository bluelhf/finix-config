{ lib, osConfig, ... }:

let
  isKivutar = osConfig.networking.hostName == "kivutar";
in
{
  local.wallpaper = {
    backend = "wallpiper";
    image = ./wallpapers/kodama.jpg;
    wallpiper.steamRoot = lib.mkIf isKivutar "/media/ilari/optane/SteamLibrary";
    wallpiper.steamClientRoot = lib.mkIf isKivutar "/home/ilari/.local/share/Steam";
  };
}
