{ config, lib, ... }:

let
  cfg = config.local.musicPlayer;
  serverValues = lib.attrValues cfg.servers;
  enabledBackends = lib.filterAttrs (_: b: b.enable) cfg.backends;

  hasSubsonic = lib.any (s: s.protocol == "subsonic") serverValues;
  hasJellyfin = lib.any (s: s.protocol == "jellyfin") serverValues;
  hasPasswordFile = lib.any (s: s.passwordFile != null) serverValues;
  defaultCount = builtins.length (lib.filter (s: s.default) serverValues);
in
{
  options.local.musicPlayer = {
    backends = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            enable = lib.mkEnableOption "music player backend";

            supportedFeatures = {
              subsonic = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this backend supports Subsonic/OpenSubsonic servers";
              };

              jellyfin = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this backend supports Jellyfin servers";
              };

              passwordFile = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this backend can load server passwords from a runtime secret file";
              };
            };
          };
        }
      );
      default = { };
      description = "Active music player backends and their supported features";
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

  config.assertions =
    [
      {
        assertion = cfg.servers == { } || enabledBackends != { };
        message = "musicPlayer: servers are declared, but no music player backend is enabled";
      }
      {
        assertion = defaultCount <= 1;
        message = "musicPlayer: at most one server may have default = true";
      }
    ]
    ++ lib.mapAttrsToList (name: b: {
      assertion = !hasSubsonic || b.supportedFeatures.subsonic;
      message = "musicPlayer: Subsonic servers are declared, but backend '${name}' does not support subsonic";
    }) enabledBackends
    ++ lib.mapAttrsToList (name: b: {
      assertion = !hasJellyfin || b.supportedFeatures.jellyfin;
      message = "musicPlayer: Jellyfin servers are declared, but backend '${name}' does not support jellyfin";
    }) enabledBackends
    ++ lib.mapAttrsToList (name: b: {
      assertion = !hasPasswordFile || b.supportedFeatures.passwordFile;
      message = "musicPlayer: passwordFile is configured, but backend '${name}' does not support passwordFile";
    }) enabledBackends;
}
