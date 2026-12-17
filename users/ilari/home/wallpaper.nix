{ lib, osConfig, ... }:

{
  local.wallpaper = {
    backend = "wallpiper";
    image = ./wallpapers/kodama.jpg;
    wallpiper.steamRoot = lib.mkIf (osConfig.networking.hostName == "kivutar") "/media/ilari/optane/SteamLibrary";
  };
}
