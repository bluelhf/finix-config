{ config, pkgs, ... }:

{
  local.browser = {
    firefox = {
      package = pkgs.firefox-devedition;
      configPath = "${config.user.homeDirectory}/.config/mozilla/firefox";
    };

    extensions.bitwarden = {
      enable = true;
      vaultUrl = "https://bitwarden.testausserveri.fi";
    };

    extensions.ublockOrigin.enable = true;

    extensions.aaltoLogin = {
      enable = true;
      username = "ilari.suhonen@aalto.fi";
    };
  };
}
