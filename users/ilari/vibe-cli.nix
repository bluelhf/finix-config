{ config, lib, pkgs, ... }:

let
  seed = pkgs.writeShellScript "vibe-keyring-seed" ''
    set -eu
    password=$(${pkgs.coreutils}/bin/cat ${config.local.secrets.files.vibe-mistral.path})
    [ -n "$password" ] || exit 0
    ${pkgs.libsecret}/bin/secret-tool clear service ai.mistral.vibe username MISTRAL_API_KEY || true
    printf %s "$password" | ${pkgs.libsecret}/bin/secret-tool store --label="Vibe: Mistral API key" service ai.mistral.vibe username MISTRAL_API_KEY
  '';
in
{
  local.secrets.files.vibe-mistral = {
    file = ../../secrets/vibe-mistral.age;
    owner = "ilari";
  };

  local.loginSession.services = lib.mkIf (config.local.loginSession.backend != "none") {
    vibe-keyring = {
      enable = true;
      command = "${seed}";
    };
  };
}
