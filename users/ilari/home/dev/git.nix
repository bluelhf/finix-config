{ config, pkgs, inputs, ... }:

let
  git = pkgs.callPackage ../../../../packages/git.nix {
    inherit inputs;
    inherit (config.local.git) identity settings;
    editor = config.local.apps.editor;
  };
in
{
  imports = [ ./git-identity.nix ];

  user.packages = [ git ];

  user.sessionVariables.GIT_CONFIG_GLOBAL = "${git}/gitconfig";
}
