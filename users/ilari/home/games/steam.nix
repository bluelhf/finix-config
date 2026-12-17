{ lib, pkgs, osConfig, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  gfx = osConfig.hardware.graphics;
  fonts = builtins.filter lib.types.package.check (osConfig.fonts.packages or [ ]);

  steamFhs = pkgs.steam.override {
    extraEnv = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "${pkgs.proton-ge-bin.steamcompattool}";
    };
    extraLibraries =
      p:
      if p.stdenv.hostPlatform.is64bit then
        [ gfx.package ] ++ gfx.extraPackages
      else
        [ gfx.package32 ] ++ gfx.extraPackages32;
    extraPkgs =
      p:
      [
        p.python3
        p.fontconfig
      ]
      ++ fonts;
  };

  steam =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = steamFhs;
        filesToPatch = [ "share/applications/steam.desktop" ];
      };
    }).config.wrap { inherit pkgs; };
in
{
  options.local.steam = {
    run = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      description = "Steam FHS runner (steam-run) configured with host graphics drivers";
    };

    protonBin = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Default Proton executable path";
    };
  };

  config = {
    assertions = [
      {
        assertion = gfx.enable && gfx.enable32Bit;
        message = "steam: requires hardware.graphics.enable and hardware.graphics.enable32Bit in the host scope";
      }
    ];

    local.steam = {
      run = steamFhs.run;
      protonBin = "${pkgs.proton-ge-bin.steamcompattool}/proton";
    };

    user.packages = [
      steam
      steamFhs.run
    ];
  };
}
