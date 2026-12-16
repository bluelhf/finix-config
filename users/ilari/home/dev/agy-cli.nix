{ pkgs, ... }:

{
  user.packages = [
    (pkgs.callPackage ../../../../packages/agy-cli.nix { })
  ];
}
