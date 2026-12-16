{ config, ... }:

{
  imports = [
    ./wifi.nix
  ];

  local.secrets.files = {
    ilari-password.file = ../../secrets/ilari-password.age;
    supersonic-password = {
      file = ../../secrets/supersonic-password.age;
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
