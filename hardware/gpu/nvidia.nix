{ config, lib, ... }:

{
  hardware.nvidia = {
    enable = true;
    modesetting.enable = lib.mkDefault true;
    power.suspend.enable = lib.mkDefault (
      lib.elem "power-manager" config.local.capabilities.provided
    );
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
