{ pkgs, lib, inputs }:

{
  package,
  keyfile ? "/etc/profiles/per-user/$USER/etc/xdg/glib-2.0/settings/keyfile",
  binName ? null,
  exePath ? null,
  binDir ? null,
  filesToPatch ? [ ],
}:
let
  wlib = inputs.nix-wrapper-modules.lib;
in
(wlib.evalModule (
  { ... }:
  {
    imports = [ wlib.modules.default ];
    config = {
      inherit package filesToPatch;
      ${if binName != null then "binName" else null} = binName;
      ${if exePath != null then "exePath" else null} = exePath;
      ${if binDir != null then "binDir" else null} = binDir;
      env.GSETTINGS_BACKEND = "keyfile";
      argv0type = cmd: ''
        _kf="${keyfile}"
        _cfg="''${XDG_CONFIG_HOME:-$HOME/.config}"
        if [ -r "$_kf" ]; then
          mkdir -p "$_cfg"
          exec ${lib.getExe pkgs.bubblewrap} \
            --dev-bind / / \
            --tmpfs "$_cfg/glib-2.0" \
            --ro-bind "$_kf" "$_cfg/glib-2.0/settings/keyfile" \
            -- ${cmd}
        else
          exec ${cmd}
        fi
      '';
    };
  }
)).config.wrap { inherit pkgs; }
