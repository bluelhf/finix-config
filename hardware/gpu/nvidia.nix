{ config, lib, ... }:

{
  hardware.nvidia = {
    enable = true;
    modesetting.enable = lib.mkDefault true;
    power.suspend.enable = lib.mkDefault (config.local.power.backend != "none");
  };

  local.host.display.environment =
    {
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    }
    // lib.optionalAttrs config.hardware.nvidia.videoAcceleration {
      LIBVA_DRIVER_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };
}
