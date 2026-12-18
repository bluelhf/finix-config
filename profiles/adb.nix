{ inputs, ... }:

{
  imports = [ inputs.community-modules.nixosModules.adb ];

  programs.adb.enable = true;

  local.grants.groups.adb = [ "adbusers" ];
}
