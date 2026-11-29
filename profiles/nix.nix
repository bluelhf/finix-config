{ modules, inputs, pkgs, ... }:

{
  imports = [
    modules.nix-daemon
    inputs.community-modules.nixosModules.nix-ld
  ];

  services.nix-daemon = {
    enable = true;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "ca-derivations"
        "dynamic-derivations"
        "recursive-nix"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
    };
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ glibc stdenv.cc.cc zlib ];
  };
}
