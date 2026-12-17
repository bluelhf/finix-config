{ config, lib, pkgs, ... }:

let
  cfg = config.local.office;
in
{
  config = lib.mkIf (cfg.enable && cfg.suite == "libreoffice") {
    environment.systemPackages = [ pkgs.libreoffice ];
  };
}
