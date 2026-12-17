{ config, lib, ... }:

let
  cfg = config.local.browser;
  ext = cfg.extensions;
  hasExtensions = ext.bitwarden.enable || ext.ublockOrigin.enable || ext.aaltoLogin.enable;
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

                ublockOrigin = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether this backend supports the uBlock Origin extension";
                };

                aaltoLogin = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether this backend supports the Aalto Login extension";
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

      ublockOrigin = {
        enable = lib.mkEnableOption "uBlock Origin browser extension";

        pinned = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Pin uBlock Origin to the browser toolbar";
        };
      };

      aaltoLogin = {
        enable = lib.mkEnableOption "Aalto Login browser extension";

        username = lib.mkOption {
          type = lib.types.str;
          example = "firstname.lastname@aalto.fi";
          description = "Aalto account username the extension logs in with (not a secret)";
        };

        passwordSecret = lib.mkOption {
          type = lib.types.str;
          default = "aalto-login-password";
          description = "Name of the secret in local.secrets.files holding the Aalto password";
        };

        otpSecret = lib.mkOption {
          type = lib.types.str;
          default = "aalto-login-otp";
          description = "Name of the secret in local.secrets.files holding the TOTP key";
        };

        pinned = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Pin Aalto Login to the browser toolbar";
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
    }) enabledBackends
    ++ lib.mapAttrsToList (name: b: {
      assertion = !ext.ublockOrigin.enable || b.supportedFeatures.extensions.ublockOrigin;
      message = "browser: extension 'ublockOrigin' is enabled, but backend '${name}' does not support it";
    }) enabledBackends
    ++ lib.mapAttrsToList (name: b: {
      assertion = !ext.aaltoLogin.enable || b.supportedFeatures.extensions.aaltoLogin;
      message = "browser: extension 'aaltoLogin' is enabled, but backend '${name}' does not support it";
    }) enabledBackends;
}
