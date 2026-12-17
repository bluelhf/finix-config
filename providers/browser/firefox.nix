{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.browser;
  ff = cfg.firefox;
  bw = cfg.extensions.bitwarden;
  ubo = cfg.extensions.ublockOrigin;
  al = cfg.extensions.aaltoLogin;
  wlib = inputs.nix-wrapper-modules.lib;

  bitwardenId = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
  bitwardenXpi = pkgs.fetchurl {
    url = "https://addons.mozilla.org/firefox/downloads/file/5382183/bitwarden_password_manager-2026.11.1.xpi";
    hash = "sha256-74v3nw3rAD/0saiIMn5NxRItTm+MwU5JIOgkYmbIFe4=";
  };

  ublockOriginId = "uBlock0@raymondhill.net";
  ublockOriginXpi = pkgs.fetchurl {
    url = "https://addons.mozilla.org/firefox/downloads/file/5316374/ublock_origin-1.77.4.xpi";
    hash = "sha256-X/1SuGPVoCpjlCPpAlL3p/iGbFWZ42CXD00fad/Et0o=";
  };

  aaltoLoginId = "aaltologin@local";
  aaltoLoginXpi = pkgs.callPackage ../../packages/aalto-login { };

  policies =
    lib.optionalAttrs (!cfg.accountNudges) {
      DisableAccounts = true;
      UserMessaging = {
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
      };
    }
    // {
      FirefoxHome =
        {
          Search = true;
          TopSites = true;
        }
        // lib.optionalAttrs (!cfg.accountNudges) {
          Pocket = false;
        }
        // lib.optionalAttrs (!cfg.homepageSponsoredContent) {
          SponsoredTopSites = false;
          SponsoredPocket = false;
          Snippets = false;
          Highlights = false;
          Weather = false;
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
    }
    // lib.optionalAttrs ubo.enable {
      ExtensionSettings.${ublockOriginId} = {
        installation_mode = "force_installed";
        install_url = "file://${ublockOriginXpi}";
        default_area = if ubo.pinned then "navbar" else "menupanel";
      };
    }
    // lib.optionalAttrs al.enable {
      ExtensionSettings.${aaltoLoginId} = {
        installation_mode = "force_installed";
        install_url = "file://${aaltoLoginXpi}";
        default_area = if al.pinned then "navbar" else "menupanel";
      };
      # the patched XPI is unsigned (META-INF signature stripped)
      Preferences."xpinstall.signatures.required" = {
        Value = false;
      };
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

  enabled = cfg.backends.firefox.enable or false;
  isDefault = enabled && cfg.default == "firefox";
in
{
  options.local.browser.firefox = {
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

  config = lib.mkMerge [
    {
      local.browser = {
        default = lib.mkDefault "firefox";
        backends.firefox = {
          enable = lib.mkDefault true;
          supportedFeatures = {
            accountNudgesToggle = true;
            homepageSponsoredContentToggle = true;
            extensions = {
              bitwarden = true;
              ublockOrigin = true;
              aaltoLogin = true;
            };
          };
        };
      };
    }

    (lib.mkIf enabled {
      user.packages = [ firefox ];
    })

    (lib.mkIf isDefault {
      user.mimeApps = {
        "x-scheme-handler/http" = lib.mkDefault desktopFile;
        "x-scheme-handler/https" = lib.mkDefault desktopFile;
      };
      local.apps.browser = lib.getExe firefox;
    })
  ];
}
