{ pkgs, ... }:

{
  user.packages = with pkgs; [
    claude-code
  ];
}
