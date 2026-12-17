{ ... }:

{
  local.chat = {
    matrix = {
      enable = true;
      client = "fluffychat";
    };
    discord = {
      enable = true;
      client = "vesktop";
    };
    telegram = {
      enable = true;
      client = "telegram-desktop";
    };
  };

  imports = [
    ../../../providers/chat/telegram-desktop.nix
    ../../../providers/chat/vesktop.nix
    ../../../providers/chat/fluffychat.nix
  ];
}
