{ config, lib, pkgs, osConfig, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  waybarPkg = pkgs.callPackage ../../../packages/waybar.nix { };

  audioCmds = lib.attrByPath [ "local" "audio" "commands" ] { } osConfig;
  networkCmds = lib.attrByPath [ "local" "network" "commands" ] { } osConfig;

  commands = {
    "@launcher@" = toString (config.local.apps.launcher or "");
    "@brightnessctl@" = lib.getExe pkgs.brightnessctl;
    "@blueman-manager@" = lib.getExe' pkgs.blueman "blueman-manager";
    "@rfkill@" = lib.getExe' pkgs.util-linux "rfkill";
    "@audio-mixer@" = toString (audioCmds.mixer or "");
    "@audio-toggle-mute@" = toString (audioCmds.toggleMute or "");
    "@network-editor@" = toString (networkCmds.connectionEditor or "");
    "@compositor-exit@" = toString (config.local.compositor.exitCommand or "");
  };

  waybar =
    (wlib.evalModule {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.waybar ];
      config = {
        package = waybarPkg;
        configFile.content =
          lib.replaceStrings (lib.attrNames commands) (lib.attrValues commands)
            (builtins.readFile ./waybar/config.jsonc);
        "style.css".path = ./waybar/style.css;
      };
    }).config.wrap { inherit pkgs; };
in
{
  user.packages = [ waybar ];

  local.displaySession.services.waybar = {
    enable = lib.mkDefault true;
    command = lib.getExe waybar;
  };

  local.capabilities = {
    exclusive = [ "status-bar" ];
    providers.waybar = {
      enable = config.local.displaySession.services.waybar.enable;
      provides = [ "status-bar" ];
    };
  };
}
