{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.users;

  userModule =
    { name, config, ... }:
    let
      xdgDir = pkgs.runCommand "user-${name}-xdg" { } ''
        mkdir -p $out/etc/xdg
        ${lib.concatMapAttrsStringSep "\n" (
          rel: f:
          let
            src = if f.source != null then f.source else pkgs.writeText (baseNameOf rel) f.text;
          in
          ''
            mkdir -p "$out/etc/xdg/$(dirname ${lib.escapeShellArg rel})"
            ln -s ${lib.escapeShellArg "${src}"} "$out/etc/xdg/${rel}"
          ''
        ) config.user.xdgConfigFiles}
      '';

      ini = pkgs.formats.ini { };
    in
    {
      options = {
        user = {
          name = lib.mkOption {
            type = lib.types.str;
            default = name;
            description = "Username";
          };

          homeDirectory = lib.mkOption {
            type = lib.types.str;
            default = "/home/${name}";
            description = "Home directory path";
          };

          packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ ];
            description = "Packages installed in this user's profile";
          };

          shell = lib.mkOption {
            type = lib.types.nullOr lib.types.package;
            default = null;
            description = "Login shell package for this user";
          };

          sessionVariables = lib.mkOption {
            type = lib.types.attrsOf (lib.types.nullOr lib.types.str);
            default = { };
            description = "Per-user session environment variables";
          };

          xdgConfigFiles = lib.mkOption {
            type = lib.types.attrsOf (
              lib.types.submodule {
                options = {
                  text = lib.mkOption {
                    type = lib.types.nullOr lib.types.lines;
                    default = null;
                  };

                  source = lib.mkOption {
                    type = lib.types.nullOr lib.types.path;
                    default = null;
                  };
                };
              }
            );
            default = { };
            description = "Files placed under the user's XDG_CONFIG_DIRS (/etc/profiles/per-user/<name>/etc/xdg)";
          };

          mimeApps = lib.mkOption {
            type = lib.types.attrsOf (
              lib.types.coercedTo lib.types.str lib.singleton (lib.types.listOf lib.types.str)
            );
            default = { };
            description = "Default XDG MIME application associations";
          };

          glibKeyfile = lib.mkOption {
            type = lib.types.lines;
            default = "";
            description = "GLib keyfile settings mounted for bwrapped GLib apps";
          };

          allPackages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            internal = true;
            readOnly = true;
            default =
              config.user.packages
              ++ lib.optional (config.user.shell != null) config.user.shell
              ++ lib.optional (config.user.xdgConfigFiles != { }) xdgDir;
          };
        };

        assertions = lib.mkOption {
          type = lib.types.listOf lib.types.unspecified;
          default = [ ];
        };

        warnings = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
        };
      };

      config = {
        user.xdgConfigFiles = lib.mkMerge [
          (lib.mkIf (config.user.mimeApps != { }) {
            "mimeapps.list".source = ini.generate "mimeapps.list" {
              "Default Applications" = lib.mapAttrs (_: lib.concatStringsSep ";") config.user.mimeApps;
            };
          })
          (lib.mkIf (config.user.glibKeyfile != "") {
            "glib-2.0/settings/keyfile".text = config.user.glibKeyfile;
          })
        ];
      };
    };

  userType = lib.types.submoduleWith {
    modules = [ userModule ];
    specialArgs = {
      inherit pkgs lib inputs;
      osConfig = config;
    };
  };

  usersWithShell = lib.filterAttrs (_: u: u.user.shell != null) cfg;

  sessionVars = lib.mapAttrs (_: u: lib.filterAttrs (_: v: v != null) u.user.sessionVariables) cfg;

  sessionVarUsers = lib.foldl' (
    acc: userName:
    lib.foldl' (
      acc2: var: acc2 // { ${var} = (acc2.${var} or [ ]) ++ [ userName ]; }
    ) acc (lib.attrNames sessionVars.${userName})
  ) { } (lib.attrNames sessionVars);

  sessionVarCollisions = lib.filterAttrs (_: users: lib.length users > 1) sessionVarUsers;
in
{
  options.local.users = lib.mkOption {
    type = lib.types.attrsOf userType;
    default = { };
    description = "Per-user wrapper environments";
  };

  config = lib.mkIf (cfg != { }) {
    security.pam.environment = lib.mkMerge [
      {
        XDG_CONFIG_DIRS.default = lib.mkBefore [
          "/etc/profiles/per-user/@{PAM_USER}/etc/xdg"
        ];
      }
      (lib.mkMerge (
        lib.mapAttrsToList (
          _: vars: lib.mapAttrs (_: value: { default = value; }) vars
        ) sessionVars
      ))
    ];

    environment.shells = lib.mapAttrsToList (
      name: u: "/etc/profiles/per-user/${name}${u.user.shell.shellPath}"
    ) usersWithShell;

    users.users = lib.mapAttrs (
      name: u:
      {
        packages = u.user.allPackages;
      }
      // lib.optionalAttrs (u.user.shell != null) {
        shell = "/etc/profiles/per-user/${name}${u.user.shell.shellPath}";
      }
    ) cfg;

    warnings = lib.concatLists (
      lib.mapAttrsToList (user: u: map (w: "[user/${user}] ${w}") u.warnings) cfg
    );

    assertions =
      lib.concatLists (
        lib.mapAttrsToList (
          user: u: map (a: a // { message = "[user/${user}] ${a.message}"; }) u.assertions
        ) cfg
      )
      ++ lib.optional (sessionVarCollisions != { }) {
        assertion = false;
        message = "[user-env] session variables defined by multiple users, but the PAM export is system-wide: "
        + lib.concatStringsSep ", " (
          lib.mapAttrsToList (var: users: "${var} (${lib.concatStringsSep ", " users})") sessionVarCollisions
        );
      };
  };
}
