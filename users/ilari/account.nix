{ config, pkgs, modules, inputs, ... }:

{
  imports = [
    modules.fish
    inputs.community-modules.nixosModules.home-manager
    ./wifi.nix
  ];

  programs.fish.enable = true;

  local.secrets.files = {
    ilari-password.file = ../../secrets/ilari-password.age;
    supersonic-password = {
      file = ../../secrets/supersonic-password.age;
      owner = "ilari";
    };
  };

  users.users.ilari = {
    isNormalUser = true;
    shell = pkgs.fish;
    passwordFile = config.local.secrets.files.ilari-password.path;
    packages = [ ];
  };

  home-manager.users.ilari.imports = [
    { _module.args.inputs = inputs; }
    ./home
    ./git.nix
    inputs.nix-index-database.homeModules.default
  ];
  home-manager.enableProfileInstall = false;
}
