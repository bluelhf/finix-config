{ config, lib, pkgs, ... }:

let
  seed = pkgs.writeShellScript "agy-keyring-seed" ''
    set -eu
    password=$(${pkgs.coreutils}/bin/cat ${config.local.secrets.files.agy-credential.path})
    [ -n "$password" ] || exit 0
    ${pkgs.libsecret}/bin/secret-tool clear service gemini username antigravity || true
    printf %s "$password" | ${pkgs.libsecret}/bin/secret-tool store --label="Antigravity CLI: Google auth" service gemini username antigravity
  '';
in
{
  local.secrets.files.agy-credential = {
    file = ../../secrets/agy-credential.age;
    owner = "ilari";
  };

  local.loginSession.services = lib.mkIf (config.local.loginSession.backend != "none") {
    agy-keyring = {
      enable = true;
      command = "${seed}";
    };
  };
}
