{ config, ... }:

{
  imports = [
    ./wifi.nix
    ./vibe-cli.nix
    ./agy-cli.nix
  ];

  local.secrets.files = {
    ilari-password.file = ../../secrets/ilari-password.age;
    supersonic-password = {
      file = ../../secrets/supersonic-password.age;
      owner = "ilari";
    };
    aalto-login-password = {
      file = ../../secrets/aalto-login-password.age;
      owner = "ilari";
    };
    aalto-login-otp = {
      file = ../../secrets/aalto-login-otp.age;
      owner = "ilari";
    };
  };

  users.users.ilari = {
    isNormalUser = true;
    passwordFile = config.local.secrets.files.ilari-password.path;
  };

  local.users.ilari.imports = [
    ./home
    ./git.nix
  ];
}
