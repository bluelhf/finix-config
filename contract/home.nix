{ lib, ... }:

{
  options.local = {
    apps = {
      browser = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "firefox";
        description = "web browser command";
      };

      terminal = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "x-terminal-emulator";
        description = "terminal emulator command";
      };

      editor = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "nano";
        description = "default terminal text editor command";
      };

      launcher = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "fuzzel";
        description = "application launcher command";
      };

      screenshot = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "screenshot";
        description = "screenshot command, takes `screen` or `region` as its argument";
      };

      locker = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "hyprlock";
        description = "screen locker command";
      };
    };

    compositor = {
      name = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        example = "hyprland";
        description = "Active compositor name";
      };

      exitCommand = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        description = "Command to cleanly exit the active compositor session";
      };
    };
  };
}
