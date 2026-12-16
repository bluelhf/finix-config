{ lib, pkgs, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;

  fuzzel =
    (wlib.evalModule {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.fuzzel ];
      config = {
        settings.colors = {
          background = "1e1e2ee6";
          text = "cdd6f4ff";
          match = "f38ba8ff";
          selection = "585b70ff";
          selection-text = "cdd6f4ff";
          selection-match = "f38ba8ff";
          counter = "7f849cff";
          border = "b4befeff";
        };
      };
    }).config.wrap { inherit pkgs; };
in
{
  user.packages = [ fuzzel ];
  local.apps.launcher = lib.getExe fuzzel;
}
