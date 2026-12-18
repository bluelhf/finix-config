{
  lib,
  pkgs,
  inputs,
  identity,
  settings,
  editor,
}:

let
  wlib = inputs.nix-wrapper-modules.lib;
in
(wlib.evalModule {
  imports = [ inputs.nix-wrapper-modules.wrapperModules.git ];
  config.settings = lib.mkMerge [
    settings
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
    (lib.mkIf (editor != null) {
      core.editor = editor;
    })
  ];
}).config.wrap { inherit pkgs; }
