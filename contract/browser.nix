{ config, lib, ... }:

let
  cfg = config.local.browser;
  ext = cfg.extensions;
  hasExtensions = ext.bitwarden.enable;
in
{
  options.local.browser = {
    backend = lib.mkOption {
      type = lib.types.enum [ "none" ];
      default = "none";
      description = "Selected backend implementing the browser role";
    };

    accountNudges = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether the browser may show account sign-in nudges";
    };

    supportedFeatures = {
      accountNudgesToggle = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend supports disabling account sign-in nudges";
      };

      extensions = {
        bitwarden = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Whether the selected backend supports the Bitwarden extension";
        };
      };

      bitwardenVaultUrl = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend supports pre-configuring a Bitwarden vault URL";
      };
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

  config = {
    local.capabilities.exclusive = [ "browser" ];

    assertions = [
      {
        assertion = cfg.backend == "none" || lib.elem "browser" config.local.capabilities.provided;
        message = "browser: backend '${cfg.backend}' did not register the 'browser' capability";
      }
      {
        assertion = cfg.backend == "none" || cfg.accountNudges || cfg.supportedFeatures.accountNudgesToggle;
        message = "browser: local.browser.accountNudges is false, but backend '${cfg.backend}' does not support accountNudgesToggle";
      }
      {
        assertion = !hasExtensions || cfg.backend != "none";
        message = "browser: extensions are enabled, but local.browser.backend is 'none'";
      }
      {
        assertion = !ext.bitwarden.enable || cfg.supportedFeatures.extensions.bitwarden;
        message = "browser: extension 'bitwarden' is enabled, but backend '${cfg.backend}' does not support it";
      }
      {
        assertion = !(ext.bitwarden.enable && ext.bitwarden.vaultUrl != null) || cfg.supportedFeatures.bitwardenVaultUrl;
        message = "browser: bitwarden.vaultUrl is set, but backend '${cfg.backend}' does not support bitwardenVaultUrl";
      }
    ];
  };
}
