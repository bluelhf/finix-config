{ pkgs, ... }:

{
  user.packages = with pkgs; [
    mistral-vibe
  ];
}
