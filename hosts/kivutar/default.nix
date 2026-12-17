{
  imports = [
    # hardware
    ./hardware.nix
    ../../hardware/pc.nix
    ../../hardware/cpu/intel.nix
    ../../hardware/gpu/nvidia.nix

    # providers
    ../../providers/boot/limine.nix
    ../../providers/privilege/sudo.nix
    ../../providers/secrets/age.nix
    ../../providers/browser/firefox-policies.nix
    ../../providers/network/networkmanager.nix
    ../../providers/login-session/sessiond-hooks.nix
    ../../providers/audio/pipewire.nix
    ../../providers/seat/seatd.nix
    ../../providers/power/zzz.nix
    ../../providers/greeter/greetd.nix
    ../../providers/office/libreoffice.nix

    # host profile
    ../../profiles/base.nix
    ../../profiles/nix.nix
    ../../profiles/vpn/aalto.nix
    ../../profiles/bluetooth.nix
    ../../profiles/gamepad.nix
    ../../profiles/console.nix
    ../../profiles/fonts.nix
    ../../profiles/desktop.nix
    ../../profiles/theme.nix
    ../../profiles/keyring.nix
    ../../profiles/tools.nix

    # users
    ../../users/ilari/account.nix
  ];

  networking.hostName = "kivutar";
  time.timeZone = "Europe/Helsinki";
  local.host.keyboardLayout = "fi";
  local.boot.maxGenerations = 10;

  local.office.enable = true;

  local.grants.users.ilari = [
    "admin"
    "graphics"
    "seat"
    "input"
    "network"
  ];
}
