{ config, lib, ... }:

let
  cfg = config.local.browser;
  ext = cfg.extensions;
  hasExtensions = ext.bitwarden.enable;
  enabledBackends = lib.filterAttrs (_: b: b.enable) cfg.backends;
in
{
  options.local.browser = {
    default = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Default browser backend name for local.apps.browser and MIME associations";
    };

    accountNudges = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether browsers may show account sign-in nudges and other account-gated features";
    };

    homepageSponsoredContent = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether browsers may show sponsored homepage content such as sponsored items and widgets";
    };

    backends = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            enable = lib.mkEnableOption "browser backend";

            supportedFeatures = {
              accountNudgesToggle = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this backend supports disabling account sign-in nudges";
              };

              homepageSponsoredContentToggle = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this backend supports hiding sponsored homepage content";
              };

              extensions = {
                bitwarden = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether this backend supports the Bitwarden extension";
                };
              };
            };
          };
        }
      );
      default = { };
      description = "Active browser backends and their supported features";
    };

    extensions = {
      bitwarden = {
        enable = lib.mkEnableOption "Bitwarden browser extension";

        vaultUrl = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "https://bitwarden.testausserveri.fi";
          description = "Self-hosted Bitwarden vault base URL";
        };

        privateBrowsing = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Allow Bitwarden in private browsing windows";
        };

        pinned = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Pin Bitwarden to the browser toolbar";
        };
      };
    };
  };

  config.assertions =
    [
      {
        assertion = !hasExtensions || enabledBackends != { };
        message = "browser: extensions are enabled, but no browser backend is enabled";
      }
      {
        assertion = cfg.default == null || enabledBackends ? ${cfg.default};
        message = "browser: local.browser.default is '${toString cfg.default}', which is not an enabled backend";
      }
    ]
    ++ lib.mapAttrsToList (name: b: {
      assertion = cfg.accountNudges || b.supportedFeatures.accountNudgesToggle;
      message = "browser: local.browser.accountNudges is false, but backend '${name}' does not support accountNudgesToggle";
    }) enabledBackends
    ++ lib.mapAttrsToList (name: b: {
      assertion = cfg.homepageSponsoredContent || b.supportedFeatures.homepageSponsoredContentToggle;
      message = "browser: local.browser.homepageSponsoredContent is false, but backend '${name}' does not support homepageSponsoredContentToggle";
    }) enabledBackends
    ++ lib.mapAttrsToList (name: b: {
      assertion = !ext.bitwarden.enable || b.supportedFeatures.extensions.bitwarden;
      message = "browser: extension 'bitwarden' is enabled, but backend '${name}' does not support it";
    }) enabledBackends;
}
