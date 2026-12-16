{ lib, pkgs, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  yaml = pkgs.formats.yaml { };

  ghConfig = yaml.generate "gh-config.yml" {
    version = "1";
    git_protocol = "https";
    aliases.co = "pr checkout";
  };

  gh =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = pkgs.gh;
        runShell = [
          ''
            _gh_dir="''${GH_CONFIG_DIR:-''${XDG_CONFIG_HOME:-$HOME/.config}/gh}"
            mkdir -p "$_gh_dir"
            ln -sf ${lib.escapeShellArg "${ghConfig}"} "$_gh_dir/config.yml"
          ''
        ];
      };
    }).config.wrap { inherit pkgs; };

  helper = [ "" "!${lib.getExe gh} auth git-credential" ];
in
{
  imports = [ ./git-identity.nix ];

  user.packages = [ gh ];

  local.git.settings.credential = {
    "https://github.com".helper = helper;
    "https://gist.github.com".helper = helper;
  };
}
