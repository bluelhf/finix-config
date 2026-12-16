{ pkgs, ... }:

{
  user.packages = [
    pkgs.vesktop
    pkgs.fluffychat
  ];
}
