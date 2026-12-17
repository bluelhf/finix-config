{ config, lib, pkgs, ... }:

let
  platform = "telegram";
  client = "telegram-desktop";
  pkg = pkgs.telegram-desktop;
  prefs = config.local.chat.${platform};
  selected = prefs.enable && prefs.client == client;
in
{
  config = {
    local.chat.clients.${client} = lib.mkDefault {
      inherit platform;
    };

    user.packages = lib.mkIf selected [ pkg ];
  };
}
