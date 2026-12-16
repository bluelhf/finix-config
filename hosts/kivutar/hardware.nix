{ ... }:

{
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/626ee812-b613-4023-b402-04e2506c41e7";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/352A-2442";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  fileSystems."/media/ilari/optane" = {
    device = "/dev/disk/by-uuid/7c3bfb81-47dc-4e3f-949d-548f3ec7a8bf";
    fsType = "ext4";
  };
}
