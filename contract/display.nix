{ lib, ... }:

let
  matchType = lib.types.attrTag {
    connector = lib.mkOption {
      type = lib.types.str;
      example = "eDP-1";
      description = "Match output by DRM connector name";
    };

    description = lib.mkOption {
      type = lib.types.str;
      example = "Dell Inc. DELL U2723QE";
      description = "Match output by EDID description";
    };
  };

  modeType = lib.types.attrTag {
    preferred = lib.mkOption {
      type = lib.types.submodule { };
      description = "Use the monitor's preferred resolution and refresh rate";
    };

    custom = lib.mkOption {
      type = lib.types.submodule {
        options = {
          width = lib.mkOption {
            type = lib.types.int;
            description = "Horizontal resolution in pixels";
          };

          height = lib.mkOption {
            type = lib.types.int;
            description = "Vertical resolution in pixels";
          };

          refresh = lib.mkOption {
            type = lib.types.nullOr lib.types.number;
            default = null;
            description = "Refresh rate in Hz";
          };
        };
      };
      description = "Explicit resolution and optional refresh rate";
    };
  };

  positionType = lib.types.attrTag {
    auto = lib.mkOption {
      type = lib.types.submodule { };
      description = "Let the compositor place the output automatically";
    };

    coords = lib.mkOption {
      type = lib.types.submodule {
        options = {
          x = lib.mkOption {
            type = lib.types.int;
            description = "Horizontal coordinate in logical pixels";
          };

          y = lib.mkOption {
            type = lib.types.int;
            description = "Vertical coordinate in logical pixels";
          };
        };
      };
      description = "Explicit logical coordinates in the virtual desktop";
    };
  };

  scaleType = lib.types.either (lib.types.enum [ "auto" ]) lib.types.number;

  transformType = lib.types.enum [
    "normal"
    "90"
    "180"
    "270"
    "flipped"
    "flipped-90"
    "flipped-180"
    "flipped-270"
  ];

  outputOptions = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether the output is enabled";
    };

    mode = lib.mkOption {
      type = modeType;
      default = { preferred = { }; };
      description = "Resolution and refresh rate selection";
    };

    position = lib.mkOption {
      type = positionType;
      default = { auto = { }; };
      description = "Output placement in the virtual desktop";
    };

    scale = lib.mkOption {
      type = scaleType;
      default = 1;
      description = "Display scale factor, or 'auto'";
    };

    transform = lib.mkOption {
      type = transformType;
      default = "normal";
      description = "Rotation and reflection transform";
    };
  };
in
{
  options.local.host.display = {
    softwareCursor = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "true if the host's display doesn't have a hardware cursor";
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Extra session environment variables required by the host's display hardware";
    };

    default = lib.mkOption {
      type = lib.types.submodule {
        options = outputOptions;
      };
      default = { };
      description = "Fallback configuration for unmatched or hotplugged outputs";
    };

    outputs = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = outputOptions // {
            match = lib.mkOption {
              type = matchType;
              description = "How to identify this physical output";
            };
          };
        }
      );
      default = { };
      description = "Named physical output configurations for this host";
    };
  };
}
