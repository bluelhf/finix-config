{ config, lib, pkgs, inputs, osConfig, ... }:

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

  # Decrypted secret files (see users/*/account.nix); default to the
  # standard /run/secrets location when the declaration can't be seen.
  passwordPath = lib.attrByPath [
    "local"
    "secrets"
    "files"
    al.passwordSecret
    "path"
  ] "/run/secrets/${al.passwordSecret}" osConfig;
  otpPath = lib.attrByPath [
    "local"
    "secrets"
    "files"
    al.otpSecret
    "path"
  ] "/run/secrets/${al.otpSecret}" osConfig;

  # The wrapper owns the extension's managed-storage manifest: it is
  # rendered from /run/secrets at every launch (as the user, under umask
  # 077), and removed again when the extension is disabled. No activation
  # script or system-level module is involved, so no root-owned directories
  # and no stale plaintext left behind.
  managedStorageHook = pkgs.writeShellScript "firefox-aaltologin-managed-storage" ''
    manifest_dir="''${HOME}/.mozilla/managed-storage"
    manifest="''${manifest_dir}/${aaltoLoginId}.json"
    ${if al.enable then ''
      if [ -r ${lib.escapeShellArg passwordPath} ] && [ -r ${lib.escapeShellArg otpPath} ]; then
        umask 077
        mkdir -p "$manifest_dir"
        tmp="$(mktemp "$manifest_dir/${aaltoLoginId}.json.XXXXXX")"
        if ${pkgs.jq}/bin/jq -n \
          --arg name ${lib.escapeShellArg aaltoLoginId} \
          --arg description "Aalto login credentials" \
          --arg username ${lib.escapeShellArg al.username} \
          --arg password "$(cat ${lib.escapeShellArg passwordPath})" \
          --arg totpKey "$(cat ${lib.escapeShellArg otpPath})" \
          '{ name: $name, description: $description, type: "storage",
             data: { username: $username, password: $password, totpKey: $totpKey } }' \
          > "$tmp"; then
          chmod 0600 "$tmp"
          mv -f "$tmp" "$manifest"
        else
          rm -f "$tmp"
          echo "firefox: failed to render ${aaltoLoginId} managed-storage manifest" >&2
        fi
      else
        echo "firefox: aalto login secrets unreadable, skipping managed-storage manifest" >&2
      fi
    '' else ''
      rm -f "$manifest"
    ''}
  '';

  firefox = (wlib.evalModule {
    imports = [ wlib.modules.default ];
    config = {
      package = basePkg;
      # "shell" (not "binary") so the runShell hook can execute
      wrapperImplementation = "shell";
      env = lib.optionalAttrs (ff.configPath != null) {
        MOZ_APP_DATA = ff.configPath;
        MOZ_LEGACY_PROFILES = "1";
      };
      runShell = [ managedStorageHook ];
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
      assertions = [
        {
          assertion = !al.enable || (osConfig.local.secrets.files ? ${al.passwordSecret});
          message = "browser(firefox): extensions.aaltoLogin is enabled, but local.secrets.files.'${al.passwordSecret}' is not declared (e.g. in the user's account.nix)";
        }
        {
          assertion = !al.enable || (osConfig.local.secrets.files ? ${al.otpSecret});
          message = "browser(firefox): extensions.aaltoLogin is enabled, but local.secrets.files.'${al.otpSecret}' is not declared (e.g. in the user's account.nix)";
        }
      ];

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
