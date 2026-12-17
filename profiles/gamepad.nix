{ pkgs, lib, ... }:

{
  boot.kernelModules = [
    "uinput"
    "hid-microsoft"
    "xpadneo"
  ];

  services.udev.packages = lib.singleton (
    pkgs.writeTextFile {
      name = "gamepad-udev-rules";
      text = ''
        KERNEL=="uinput", SUBSYSTEM=="misc", MODE="0660", GROUP="input", TAG+="uaccess", OPTIONS+="static_node=uinput"
        SUBSYSTEM=="hidraw", MODE="0660", GROUP="input", TAG+="uaccess"
        SUBSYSTEM=="input", KERNEL=="event*", MODE="0660", GROUP="input", TAG+="uaccess"
        SUBSYSTEM=="input", KERNEL=="js*", MODE="0660", GROUP="input", TAG+="uaccess"
      '';
      destination = "/etc/udev/rules.d/88-gamepad.rules";
    }
  );
}
