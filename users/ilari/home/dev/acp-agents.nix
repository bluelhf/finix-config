{ config, lib, ... }:

{
  options.local.acp.agents = lib.mkOption {
    description = "ACP agent servers declared for IDE integration";
    default = { };
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          command = lib.mkOption {
            type = lib.types.str;
            description = "absolute path to the agent's ACP server executable";
          };
          args = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
            description = "command-line arguments that start the agent in ACP mode";
          };
          use_idea_mcp = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "whether the agent can use the IDE tools through the integrated MCP server";
          };
          use_custom_mcp = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "whether the agent can use the configured MCP servers";
          };
        };
      }
    );
  };
}
