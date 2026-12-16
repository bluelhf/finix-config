{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.browser;
  ff = cfg.firefox;
  bw = cfg.extensions.bitwarden;
  wlib = inputs.nix-wrapper-modules.lib;

  bitwardenId = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
  bitwardenXpi = pkgs.fetchurl {
    url = "https://addons.mozilla.org/firefox/downloads/file/5382183/bitwarden_password_manager-2026.11.1.xpi";
    hash = "sha256-74v3nw3rAD/0saiIMn5NxRItTm+MwU5JIOgkYmbIFe4=";
  };

  policies =
    lib.optionalAttrs (!cfg.accountNudges) {
      DisableAccounts = true;
      UserMessaging = {
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
      };
    }
    // lib.optionalAttrs bw.enable {
      ExtensionSettings.${bitwardenId} = {
        installation_mode = "force_installed";
        install_url = "file://${bitwardenXpi}";
        private_browsing = bw.privateBrowsing;
        default_area = if bw.pinned then "navbar" else "menupanel";
      };
    }
    // lib.optionalAttrs (bw.enable && bw.vaultUrl != null) {
      "3rdparty".Extensions.${bitwardenId}.environment.base = bw.vaultUrl;
    };

  basePkg = ff.package.override {
    extraPolicies = policies;
  };

  desktopFile = "${basePkg.meta.mainProgram or "firefox"}.desktop";

  firefox =
    if ff.configPath == null then
      basePkg
    else
      (wlib.evalModule {
        imports = [ wlib.modules.default ];
        config = {
          package = basePkg;
          wrapperImplementation = "binary";
          env = {
            MOZ_APP_DATA = ff.configPath;
            MOZ_LEGACY_PROFILES = "1";
          };
          filesToPatch = [ "share/applications/${desktopFile}" ];
        };
      }).config.wrap { inherit pkgs; };
in
{
  options.local.browser = {
    backend = lib.mkOption {
      type = lib.types.enum [ "firefox" ];
    };

    firefox = {
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.firefox;
        description = "Firefox package to wrap";
      };

      configPath = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Override Firefox profile data directory (MOZ_APP_DATA)";
      };
    };
  };

  config = lib.mkMerge [
    {
      local.browser.backend = lib.mkDefault "firefox";
    }

    (lib.mkIf (cfg.backend == "firefox") {
      local.browser.supportedFeatures = {
        accountNudgesToggle = true;
        extensions.bitwarden = true;
        bitwardenVaultUrl = true;
      };

      local.capabilities.providers.firefox = {
        enable = true;
        provides = [ "browser" ];
      };

      user = {
        packages = [ firefox ];
        mimeApps = {
          "x-scheme-handler/http" = lib.mkDefault desktopFile;
          "x-scheme-handler/https" = lib.mkDefault desktopFile;
        };
      };

      local.apps.browser = lib.getExe firefox;
    })
  ];
}
