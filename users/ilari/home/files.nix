{ pkgs, inputs, ... }:

let
  dolphin = pkgs.callPackage ../../../packages/dolphin.nix { inherit inputs; };
in
{
  user = {
    packages = [
      dolphin
      pkgs.kdePackages.breeze # color schemes for other KDE apps
    ];

    mimeApps = {
      "inode/directory" = [ "org.kde.dolphin.desktop" ];
    };
  };
}
