{ config, pkgs, modules, ... }:

let
  pam = "${pkgs.gnome-keyring}/lib/security/pam_gnome_keyring.so";
in
{
  imports = [ modules.gnome-keyring ];

  programs.gnome-keyring.enable = true;

  local.capabilities = {
    exclusive = [ "secret-service" ];
    providers.gnome-keyring = {
      enable = config.programs.gnome-keyring.enable;
      provides = [ "secret-service" ];
    };
  };

  local.greeter = {
    pamAuthBefore = ''
      auth optional pam_unix.so likeauth nullok
      auth optional ${pam}
    '';
    pamSessionAfter = "session optional ${pam} auto_start";
  };
}
