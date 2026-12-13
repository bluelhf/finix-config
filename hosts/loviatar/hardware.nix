# host-specific hardware config (Lenovo ThinkStation P520)
{ ... }:

{
  boot.loader.efi.canTouchEfiVariables = true;

  # current partition UUIDs on nvme0n1; update if repartitioning for Finix
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/8e1d410e-de5e-42ab-9e4c-1b808df9852b";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/DB95-1CCB";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/9128dee7-f0a5-4f26-83a9-a21609683478"; }
  ];
}
