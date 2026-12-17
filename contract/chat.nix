{ lib, config, ... }:

let
  platformType = lib.types.submodule {
    options = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether this platform is active; disabled platforms install no client";
      };

      client = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Desired client for this platform; null installs no client";
      };
    };
  };

  clientType = lib.types.submodule {
    options.platform = lib.mkOption {
      type = lib.types.str;
      description = "Chat platform this client serves (many clients may serve the same platform, e.g. matrix)";
    };
  };

  chat = config.local.chat;

  platformEntries = map (name: {
    inherit name;
    value = chat.${name};
  }) [ "matrix" "discord" "telegram" ];

  badClients = lib.filter (
    e:
    e.value.enable
    && e.value.client != null
    && !(chat.clients ? ${e.value.client} && chat.clients.${e.value.client}.platform == e.name)
  ) platformEntries;

in
{
  options.local.chat = {
    clients = lib.mkOption {
      type = lib.types.attrsOf clientType;
      default = { };
      description = "Available chat clients and the platform each serves";
    };

    matrix = lib.mkOption {
      default = { };
      type = platformType;
      description = "Matrix platform preferences";
    };

    discord = lib.mkOption {
      default = { };
      type = platformType;
      description = "Discord platform preferences";
    };

    telegram = lib.mkOption {
      default = { };
      type = platformType;
      description = "Telegram platform preferences";
    };
  };

  config.assertions = [
    {
      assertion = badClients == [ ];
      message = "chat: platforms reference unknown clients or clients not serving that platform: ${
        lib.concatStringsSep ", " (map (e: "${e.name} -> ${e.value.client}") badClients)
      }";
    }
  ];
}
