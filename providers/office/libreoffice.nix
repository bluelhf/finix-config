{ config, lib, pkgs, ... }:

let
  cfg = config.local.office;
in
{
  config = lib.mkIf (cfg.enable && cfg.suite == "libreoffice") {
    environment.systemPackages = [ (import ../../packages/libreoffice/default.nix { inherit pkgs; }) ];
  };
}
