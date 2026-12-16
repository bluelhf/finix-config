{ config, lib, pkgs, ... }:

let
  cfg = config.local.browser;
  bw = cfg.extensions.bitwarden;

  bitwardenId = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
  bitwardenXpi = pkgs.fetchurl {
    url = "https://addons.mozilla.org/firefox/downloads/file/5382183/bitwarden_password_manager-2026.11.1.xpi";
    hash = "sha256-74v3nw3rAD/0saiIMn5NxRItTm+MwU5JIOgkYmbIFe4=";
  };

  pkg = config.programs.firefox.finalPackage;
  desktopFile = "${pkg.meta.mainProgram or "firefox"}.desktop";
in
{
  options.local.browser.backend = lib.mkOption {
    type = lib.types.enum [ "firefox" ];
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

      programs.firefox = {
        enable = true;
        policies = lib.mkMerge [
          (lib.mkIf (!cfg.accountNudges) {
            DisableAccounts = true;
            UserMessaging = {
              FeatureRecommendations = false;
              MoreFromMozilla = false;
              SkipOnboarding = true;
            };
          })
          (lib.mkIf bw.enable {
            ExtensionSettings.${bitwardenId} = {
              installation_mode = "force_installed";
              install_url = "file://${bitwardenXpi}";
              private_browsing = bw.privateBrowsing;
              default_area = if bw.pinned then "navbar" else "menupanel";
            };
          })
          (lib.mkIf (bw.enable && bw.vaultUrl != null) {
            "3rdparty".Extensions.${bitwardenId}.environment.base = bw.vaultUrl;
          })
        ];
      };

      xdg.mimeApps = {
        enable = lib.mkDefault true;
        defaultApplications = {
          "x-scheme-handler/http" = lib.mkDefault desktopFile;
          "x-scheme-handler/https" = lib.mkDefault desktopFile;
        };
      };

      local.apps.browser = lib.getExe pkg;
    })
  ];
}
