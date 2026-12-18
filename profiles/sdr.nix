{ pkgs, lib, ... }:

{
  users.groups.plugdev = { };
  local.grants.groups.sdr = [ "plugdev" ];

  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "bladerf-udev-rules";
      text = ''
        SUBSYSTEM=="usb", ATTR{idVendor}=="2cf0", ATTR{idProduct}=="5246", MODE="0660", GROUP="plugdev"
        SUBSYSTEM=="usb", ATTR{idVendor}=="2cf0", ATTR{idProduct}=="5250", MODE="0660", GROUP="plugdev"
        SUBSYSTEM=="usb", ATTR{idVendor}=="1d50", ATTR{idProduct}=="6066", MODE="0660", GROUP="plugdev"
      '';
      destination = "/etc/udev/rules.d/88-bladerf.rules";
    })
    (pkgs.writeTextFile {
      name = "android-mtk-udev-rules";
      text = ''
        SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", MODE="0660", GROUP="plugdev", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
        SUBSYSTEM=="tty", ATTRS{idVendor}=="0e8d", MODE="0660", GROUP="plugdev", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
        SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0660", GROUP="plugdev", TAG+="uaccess"
      '';
      destination = "/etc/udev/rules.d/51-android.rules";
    })
  ];
}
