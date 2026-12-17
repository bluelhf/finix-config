{ pkgs, ... }:

{
  imports = [
    ./steam.nix
    ./prism-instances.nix
    ./fabulously-optimized.nix
  ];

  local.prism.defaultSettings = {
    Language = "en_GB";
    ApplicationTheme = "system";
    IconTheme = "breeze_dark";
    EnableCat = "true";
    BackgroundCat = "rory";
    JavaPath = "${pkgs.jdk25}/bin/java";
    AutomaticJavaDownload = "false";
    UserAskedAboutAutomaticJavaDownload = "true";
    MaxMemAlloc = "4096";
    MinMemAlloc = "512";
  };
}
