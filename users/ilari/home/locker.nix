{ lib, pkgs, osConfig, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  wallpaper = ./wallpapers/dark-forest.jpg;
  pamService = lib.attrByPath [ "local" "screenLock" "pamService" ] null osConfig;
  hyprlockEnabled = lib.attrByPath [ "programs" "hyprlock" "enable" ] false osConfig;
  font = "JetBrainsMono Nerd Font";

  hyprlock =
    (wlib.evalModule {
      imports = [ inputs.nix-wrapper-modules.wrapperModules.hyprlock ];
      config = {
        package = osConfig.programs.hyprlock.package;
        settings = {
          general = {
            hide_cursor = true;
            ignore_empty_input = true;
          };

          auth = {
            "pam:enabled" = true;
            "pam:module" = pamService;
          };

          background = [
            {
              monitor = "";
              path = "${wallpaper}";
              blur_passes = 2;
              blur_size = 4;
              brightness = 0.8;
            }
          ];

          label = [
            {
              monitor = "";
              text = "$TIME";
              color = "rgb(205, 214, 244)";
              font_size = 72;
              font_family = font;
              position = "0, 120";
              halign = "center";
              valign = "center";
              shadow_passes = 2;
            }
            {
              monitor = "";
              text = ''cmd[update:60000] date +"%A, %d %B"'';
              color = "rgb(180, 190, 254)";
              font_size = 18;
              font_family = font;
              position = "0, 45";
              halign = "center";
              valign = "center";
              shadow_passes = 1;
            }
          ];

          input-field = [
            {
              monitor = "";
              size = "280, 48";
              outline_thickness = 2;
              dots_size = 0.25;
              dots_spacing = 0.3;
              dots_center = true;
              outer_color = "rgb(180, 190, 254)";
              inner_color = "rgba(30, 30, 46, 0.85)";
              font_color = "rgb(205, 214, 244)";
              check_color = "rgb(249, 226, 175)";
              fail_color = "rgb(243, 139, 168)";
              fade_on_empty = false;
              placeholder_text = ''<span foreground="##a6adc8">Password...</span>'';
              fail_text = ''<i>$FAIL ($ATTEMPTS)</i>'';
              rounding = 12;
              position = "0, -60";
              halign = "center";
              valign = "center";
            }
          ];
        };
      };
    }).config.wrap { inherit pkgs; };
in
{
  assertions = [
    {
      assertion = hyprlockEnabled;
      message = "locker: hyprlock requires programs.hyprlock.enable = true in the host scope";
    }
    {
      assertion = pamService != null;
      message = "locker: hyprlock requires local.screenLock.pamService to be provided by the host scope";
    }
  ];

  user.packages = [ hyprlock ];
  local.apps.locker = lib.getExe hyprlock;
}
