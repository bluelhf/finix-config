{ pkgs, inputs, ... }:

let
  nixIndexPkgs = inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  user.packages = [
    nixIndexPkgs.comma-with-db
    nixIndexPkgs.nix-index-with-db
  ];
}
