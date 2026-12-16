{ config, lib, ... }:

let
  cfg = config.local.musicPlayer;
  serverValues = lib.attrValues cfg.servers;

  hasSubsonic = lib.any (s: s.protocol == "subsonic") serverValues;
  hasJellyfin = lib.any (s: s.protocol == "jellyfin") serverValues;
  hasPasswordFile = lib.any (s: s.passwordFile != null) serverValues;
  defaultCount = builtins.length (lib.filter (s: s.default) serverValues);
in
{
  options.local.musicPlayer = {
    backend = lib.mkOption {
      type = lib.types.enum [ "none" ];
      default = "none";
      description = "Selected backend implementing the music player role";
    };

    supportedFeatures = {
      subsonic = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend supports Subsonic/OpenSubsonic servers";
      };

      jellyfin = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend supports Jellyfin servers";
      };

      passwordFile = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend can load server passwords from a runtime secret file";
      };
    };

    servers = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = {
              displayName = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "Human-readable name for the server";
              };

              protocol = lib.mkOption {
                type = lib.types.enum [ "subsonic" "jellyfin" ];
                description = "Media server API protocol";
              };

              url = lib.mkOption {
                type = lib.types.str;
                description = "Primary server URL";
              };

              altUrl = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Optional alternate server URL";
              };

              username = lib.mkOption {
                type = lib.types.str;
                description = "Account username on the server";
              };

              passwordFile = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Path to runtime-decrypted password file";
              };

              default = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this is the default server on startup";
              };
            };
          }
        )
      );
      default = { };
      description = "Declarative music server connections";
    };
  };

  config = {
    local.capabilities.exclusive = [ "music-player" ];

    assertions = [
      {
        assertion = cfg.backend == "none" || lib.elem "music-player" config.local.capabilities.provided;
        message = "musicPlayer: backend '${cfg.backend}' did not register the 'music-player' capability";
      }
      {
        assertion = cfg.servers == { } || cfg.backend != "none";
        message = "musicPlayer: servers are declared, but local.musicPlayer.backend is 'none'";
      }
      {
        assertion = !hasSubsonic || cfg.supportedFeatures.subsonic;
        message = "musicPlayer: Subsonic servers are declared, but backend '${cfg.backend}' does not support subsonic";
      }
      {
        assertion = !hasJellyfin || cfg.supportedFeatures.jellyfin;
        message = "musicPlayer: Jellyfin servers are declared, but backend '${cfg.backend}' does not support jellyfin";
      }
      {
        assertion = !hasPasswordFile || cfg.supportedFeatures.passwordFile;
        message = "musicPlayer: passwordFile is configured, but backend '${cfg.backend}' does not support passwordFile";
      }
      {
        assertion = defaultCount <= 1;
        message = "musicPlayer: at most one server may have default = true";
      }
    ];
  };
}
