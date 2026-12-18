{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

let
  wlib = inputs.nix-wrapper-modules.lib;
  acpSrc = "${config.acpJson}";
in
{
  options.acpJson = lib.mkOption {
    type = lib.types.package;
    default = pkgs.writeText "acp.json" ''{"agent_servers":{}}'';
    description = ''
      ACP client config (acp.json) bind-mounted over ~/.jetbrains/acp.json
      inside the wrapper's bubblewrap sandbox. Override to declare agent
      servers; the host file is never touched.
    '';
  };

  config = {
    runShell = lib.mkBefore [ ''
      _acp_src=${lib.escapeShellArg acpSrc}
      _acp_state="''${XDG_STATE_HOME:-$HOME/.local/state}/jetbrains-acp/$(basename "$_acp_src")"
      mkdir -p "$(dirname "$_acp_state")"
      install -m644 "$_acp_src" "$_acp_state"
    '' ];

    argv0type = cmd: ''
      _acp_src=${lib.escapeShellArg acpSrc}
      _acp_state="''${XDG_STATE_HOME:-$HOME/.local/state}/jetbrains-acp/$(basename "$_acp_src")"
      _acp_dst="$HOME/.jetbrains/acp.json"
      if [ -r "$_acp_state" ]; then
        if [ -e "$_acp_dst" ]; then
          exec ${lib.getExe pkgs.bubblewrap} \
            --dev-bind / / \
            --bind "$_acp_state" "$_acp_dst" \
            -- ${cmd}
        else
          exec ${lib.getExe pkgs.bubblewrap} \
            --dev-bind / / \
            --tmpfs "$HOME/.jetbrains" \
            --bind "$_acp_state" "$_acp_dst" \
            -- ${cmd}
        fi
      else
        exec ${cmd}
      fi
    '';
  };
}
