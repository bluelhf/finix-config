{ ... }:

{
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/eb1cfb7c-a5de-4cec-acdb-4d73afe5a68f";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/1AAA-A39E";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  fileSystems."/media/ilari/optane" = {
    device = "/dev/disk/by-uuid/7c3bfb81-47dc-4e3f-949d-548f3ec7a8bf";
    fsType = "ext4";
    options = [ "X-mount.mkdir" ];
  };
}
