{ pkgs, ... }:

{
  user.packages = [
    (pkgs.callPackage ../../../../packages/agy-cli.nix { })
  ];

  local.acp.agents."Antigravity" = {
    command = "${pkgs.callPackage ../../../../packages/acp-agent { agentId = "antigravity-acp"; }}/bin/antigravity-acp";
    args = [ "--uid=" ];
  };
}
