{ config, lib, pkgs, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;

  hyprshell =
    (wlib.evalModule (
      { config, ... }:
      {
        imports = [ wlib.modules.default ];
        config = {
          package = pkgs.hyprshell;
          flags."--config-file" = config.constructFiles.config.path;
          constructFiles.config = {
            format = "toml";
            relPath = "hyprshell-config.toml";
            value = {
              version = 4;
              windows.switch = { };
            };
          };
        };
      }
    )).config.wrap { inherit pkgs; };
in
{
  user.packages = [ hyprshell ];

  local.displaySession.services.hyprshell = {
    enable = lib.mkDefault true;
    command = "${lib.getExe hyprshell} run";
  };

  local.capabilities = {
    exclusive = [ "window-switcher" ];
    providers.hyprshell = {
      enable = config.local.displaySession.services.hyprshell.enable;
      provides = [ "window-switcher" ];
    };
  };
}
