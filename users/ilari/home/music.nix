{ lib, osConfig, ... }:

{
  local.musicPlayer.servers.vadelma = {
    displayName = "Vadelma";
    protocol = "subsonic";
    url = "https://music.ila.ri.it";
    username = "ilari";
    passwordFile = lib.attrByPath [ "local" "secrets" "files" "supersonic-password" "path" ] null osConfig;
    default = true;
  };
}
