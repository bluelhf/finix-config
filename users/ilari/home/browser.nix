{ config, pkgs, ... }:

{
  programs.firefox = {
    package = pkgs.firefox-devedition;
    configPath = "${config.xdg.configHome}/mozilla/firefox";
  };

  local.browser.extensions.bitwarden = {
    enable = true;
    vaultUrl = "https://bitwarden.testausserveri.fi";
  };
}
