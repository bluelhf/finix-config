{ config, lib, pkgs, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  identity = config.local.git.identity;

  git =
    (wlib.evalModule {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.git ];
      config.settings = lib.mkMerge [
        config.local.git.settings
        {
          user = lib.filterAttrs (_: v: v != null) {
            inherit (identity) name email;
            signingkey = identity.signingKey;
          };
        }
        (lib.mkIf (identity.signingKey != null) {
          gpg.format = "ssh";
          commit.gpgsign = true;
          tag.gpgSign = true;
        })
        (lib.mkIf (config.local.apps.editor != null) {
          core.editor = config.local.apps.editor;
        })
      ];
    }).config.wrap { inherit pkgs; };
in
{
  imports = [ ./git-identity.nix ];

  user.packages = [ git ];
}
