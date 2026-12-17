{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.prism;
  wlib = inputs.nix-wrapper-modules.lib;

  instanceCfg =
    inst:
    pkgs.writeText "instance.cfg" (
      lib.concatStringsSep "\n" (
        [
          "[General]"
          "ConfigVersion=1.3"
          "InstanceType=OneSix"
          "name=${inst.displayName}"
          "iconKey=default"
        ]
        ++ lib.optionals (inst.java != null) [
          "OverrideJavaLocation=true"
          "JavaPath=${inst.java}/lib/openjdk/bin/java"
        ]
      )
      + "\n"
    );

  defaultSettingsFile = pkgs.writeText "prismlauncher-defaults.cfg" (
    lib.concatStrings (lib.mapAttrsToList (k: v: "${k}=${v}\n") cfg.defaultSettings)
  );

  syncScript = pkgs.writeShellApplication {
    name = "prism-sync";
    runtimeInputs = with pkgs; [ coreutils findutils gawk ];
    text = ''
      prism_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/PrismLauncher"
      ${lib.optionalString (cfg.defaultSettings != { }) ''
        mkdir -p "$prism_dir"
        cfg_file="$prism_dir/prismlauncher.cfg"
        base=/dev/null
        [ -e "$cfg_file" ] && base=$cfg_file
        merged=$(mktemp)
        gawk '
          function q(s) { gsub(/\x27/, "\x27\\\x27\x27", s); return "\x27" s "\x27" }
          NR == FNR {
            eq = index($0, "=")
            k = substr($0, 1, eq - 1)
            v = substr($0, eq + 1)
            def[k] = v
            keys[n++] = k
            next
          }
          /^\[/ {
            if (in_gen) {
              for (i = 0; i < n; i++) if (!(keys[i] in seen)) print keys[i] "=" def[keys[i]]
              in_gen = 0
            }
            if ($0 == "[General]") { in_gen = 1; had_gen = 1 }
            print
            next
          }
          in_gen {
            eq = index($0, "=")
            if (eq > 0) {
              k = substr($0, 1, eq - 1)
              v = substr($0, eq + 1)
              seen[k] = 1
              if ((k in def) && index(v, "/nix/store/") == 1 && system("test -e " q(v)) != 0) {
                print k "=" def[k]
                next
              }
            }
          }
          { print }
          END {
            if (!had_gen) {
              print "[General]"
              print "ConfigVersion=1.3"
              in_gen = 1
            }
            if (in_gen) {
              for (i = 0; i < n; i++) if (!(keys[i] in seen)) print keys[i] "=" def[keys[i]]
            }
          }
        ' ${defaultSettingsFile} "$base" > "$merged"
        install -m644 "$merged" "$cfg_file"
        rm -f "$merged"
      ''}
      root="$prism_dir/instances"
      ${lib.concatMapAttrsStringSep "\n" (
        id: inst:
        let
          settings = pkgs.writeText "options.txt" (
            lib.concatStrings (lib.mapAttrsToList (k: v: "${k}:${v}\n") inst.settings)
          );
        in
        ''
          dir="$root/${id}"
          options="$dir/minecraft/options.txt"
          mkdir -p "$dir/minecraft"
          install -m644 ${inst.src}/mmc-pack.json "$dir/mmc-pack.json"
          if [ ! -e "$dir/instance.cfg" ]; then
            install -m644 ${instanceCfg inst} "$dir/instance.cfg"
          fi
          cp -rn --no-preserve=mode ${inst.src}/overrides/. "$dir/minecraft/" || true
          find "$dir/minecraft" -type l -lname '/nix/store/*' -delete
          cp -rs --no-preserve=mode ${inst.src}/links/. "$dir/minecraft/"
          install -m644 ${pkgs.writeText "allowed_symlinks.txt" "[prefix]/nix/store/\n"} "$dir/minecraft/allowed_symlinks.txt"
          ${lib.optionalString (inst.settings != { }) ''
            base=/dev/null
            for f in "$options" ${inst.src}/overrides/config/modpack_defaults/options.txt; do
              if [ -e "$f" ]; then base=$f; break; fi
            done
            merged=$(mktemp)
            gawk -F: '
              NR == FNR { k = $1; sub(/^[^:]*:/, ""); set[k] = $0; keys[n++] = k; next }
              $1 in set { print $1 ":" set[$1]; done[$1] = 1; next }
              { print }
              END { for (i = 0; i < n; i++) if (!(keys[i] in done)) print keys[i] ":" set[keys[i]] }
            ' ${settings} "$base" > "$merged"
            install -m644 "$merged" "$options"
            rm -f "$merged"
          ''}
        ''
      ) cfg.instances}
    '';
  };

  prismBase = pkgs.prismlauncher.override { jdks = [ pkgs.jdk25 ]; };

  prism =
    if cfg.instances == { } && cfg.defaultSettings == { } then
      prismBase
    else
      (wlib.evalModule {
        imports = [ wlib.modules.default ];
        config = {
          package = prismBase;
          runShell = [ (lib.getExe syncScript) ];
          filesToPatch = [ "share/applications/org.prismlauncher.PrismLauncher.desktop" ];
        };
      }).config.wrap { inherit pkgs; };
in
{
  options.local.prism = {
    defaultSettings = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "prismlauncher.cfg [General] defaults seeded when missing (stale /nix/store paths are refreshed)";
    };

    instances = lib.mkOption {
      default = { };
      description = "declarative prism launcher instances";
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = {
              displayName = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "name shown in prism";
              };

              java = lib.mkOption {
                type = lib.types.nullOr lib.types.package;
                default = null;
                description = "jdk the instance runs on, prism picks one itself when null";
              };

              settings = lib.mkOption {
                type = lib.types.attrsOf lib.types.str;
                default = { };
                example = {
                  fov = "1.0";
                  fullscreen = "true";
                };
                description = "options.txt entries set on every launch, other entries are kept";
              };

              src = lib.mkOption {
                type = lib.types.str;
                description = ''
                  instance tree: mmc-pack.json, links/ (read only files symlinked
                  into the minecraft directory) and overrides/ (copied once,
                  existing files are kept)
                '';
              };
            };
          }
        )
      );
    };
  };

  config.user.packages = [ prism ];
}
