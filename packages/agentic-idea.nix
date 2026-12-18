{
  pkgs,
  inputs,
  lib,
  ...
}:

# Public module: generic ACP (Agent Client Protocol) wiring for JetBrains IDEs.
# Expects `package` to be set by the consumer. Adds runtime ACP configuration
# without any user-specific secrets or agents.

let
  wlib = inputs.nix-wrapper-modules.lib;

  # Generic acp.json with empty agent_servers — consumers can extend
  # via their own runShell to write a custom acp.json.
  acpSetup = ''
    _acp="$HOME/.jetbrains/acp.json"
    if [ ! -e "$_acp" ]; then
      mkdir -p "$(dirname "$_acp")"
      echo '{"agent_servers":{}}' > "$_acp"
    fi
  '';
in
{
  config = {
    runShell = lib.mkBefore [ acpSetup ];
  };
}
