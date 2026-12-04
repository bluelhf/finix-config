{ pkgs, ... }:

{
  home.packages = with pkgs; [
    mistral-vibe
  ];
}
