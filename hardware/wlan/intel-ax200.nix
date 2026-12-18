{ ... }:

{
  # Intel Wi-Fi 6 AX200 (iwlwifi + iwlmvm).
  # Firmware (iwlwifi-cc-a0 / so-a0 / ty-a0 ucode) ships in linux-firmware,
  # which is already included via hardware/pc.nix.
  boot.kernelModules = [
    "iwlwifi"
    "iwlmvm"
  ];

  # Regulatory domain for Finland.
  boot.kernelParams = [ "cfg80211.ieee80211_regdom=FI" ];
}
