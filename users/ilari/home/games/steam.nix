{ lib, pkgs, osConfig, inputs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  gfx = osConfig.hardware.graphics;
  fonts = builtins.filter lib.types.package.check (osConfig.fonts.packages or [ ]);

  steamFhs = pkgs.steam.override {
    privateTmp = false;
    extraEnv = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "${pkgs.proton-ge-bin.steamcompattool}";
    };
    extraLibraries =
      p:
      if p.stdenv.hostPlatform.is64bit then
        [
          gfx.package
          p.ffmpeg_4.lib
        ]
        ++ gfx.extraPackages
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
  };

  config = {
    assertions = [
      {
        assertion = gfx.enable && gfx.enable32Bit;
        message = "steam: requires hardware.graphics.enable and hardware.graphics.enable32Bit in the host scope";
      }
    ];

    local.steam.run = steamFhs.run;

    user.packages = [
      steam
      steamFhs.run
    ];
  };
}
