{ config, pkgs, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;

  fish =
    (wlib.evalModule {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.fish ];
      config = {
        package = import ../../../packages/fish.nix { inherit (pkgs) fish; };
        env = config.user.sessionVariables;
        configFile.content = ''
          ${builtins.readFile ./fish_prompt.fish}

          if status is-interactive
            fish_config theme choose catppuccin-mocha
            set -g fish_greeting
          end
        '';
      };
    }).config.wrap { inherit pkgs; };
in
{
  user.shell = fish;
}
