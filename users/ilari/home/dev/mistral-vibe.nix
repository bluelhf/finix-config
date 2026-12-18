{ pkgs, ... }:

{
  user.packages = with pkgs; [
    mistral-vibe
  ];

  local.acp.agents."Mistral Vibe" = {
    command = "${pkgs.mistral-vibe}/bin/vibe-acp";
  };
}
