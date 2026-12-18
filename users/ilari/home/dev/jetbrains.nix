{ config, inputs, lib, pkgs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  ideaConfig = "IntelliJIdea${lib.versions.majorMinor pkgs.intellij-idea.version}";

  editorXml = pkgs.writeText "editor.xml" ''
    <application>
      <component name="EditorSettings">
        <option name="IS_WHEEL_FONTCHANGE_ENABLED" value="true" />
      </component>
    </application>
  '';

  editorFontXml = pkgs.writeText "editor-font.xml" ''
    <application>
      <component name="DefaultFont">
        <option name="VERSION" value="1" />
        <option name="FONT_SIZE" value="19" />
      </component>
    </application>
  '';

  seedOptions = dir: ''
    _cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/JetBrains/${dir}/options"
    mkdir -p "$_cfg"
    [ -e "$_cfg/editor.xml" ] || install -m644 ${lib.escapeShellArg "${editorXml}"} "$_cfg/editor.xml"
    [ -e "$_cfg/editor-font.xml" ] || install -m644 ${lib.escapeShellArg "${editorFontXml}"} "$_cfg/editor-font.xml"
  '';

  jdkSetup = ''
    mkdir -p "$HOME/.jdks"
    ln -sfn ${lib.escapeShellArg "${pkgs.jdk25}/lib/openjdk"} "$HOME/.jdks/jdk-25"
  '';

  testaustimePlugin = pkgs.fetchurl {
    name = "testaustime-intellij-0.3.1.jar";
    url = "https://plugins.jetbrains.com/plugin/download?pluginId=19408&version=0.3.1";
    hash = "sha256-XUZA/u+PNGnh1c3UmDOts1lYHt9iihtJtWXgKXW+F2s=";
  };

  ideaBase = pkgs.jetbrains.plugins.addPlugins pkgs.intellij-idea [
    testaustimePlugin
  ];

  acpJson = pkgs.writeText "acp.json" (
    builtins.toJSON {
      agent_servers = lib.mapAttrs (_: agent: {
        inherit (agent) command args use_idea_mcp use_custom_mcp;
      }) config.local.acp.agents;
    }
  );

  acpSetup = ''
    _acp="$HOME/.jetbrains/acp.json"
    [ -e "$_acp" ] && cmp -s ${acpJson} "$_acp" || install -Dm644 ${acpJson} "$_acp"
  '';

  # ── Private base: ilari's customisations ──────────────────────────────
  # Shared by both idea and kasper-idea. Provides the customised package
  # (testaustime), ACP agents, and JDK setup.

  ilariBase = {
    config = {
      package = ideaBase;
      runShell = lib.mkBefore [
        jdkSetup
        acpSetup
      ];
    };
  };

  # ── Regular idea: private base + public agentic ───────────────────────

  idea =
    (wlib.evalModule {
      imports = [
        wlib.modules.default
        ilariBase
        ../../../../packages/agentic-idea.nix
      ];
      config = {
        exePath = "bin/intellij-idea";
        binName = "intellij-idea";
        runShell = lib.mkAfter [ (seedOptions ideaConfig) ];
        filesToPatch = [ "share/applications/intellij-idea.desktop" ];
      };
    }).config.wrap { inherit pkgs; };

  # ── Kasper idea: private base + public kasper (which includes agentic) ─
  # This is the diamond: kasper-idea.nix imports agentic-idea.nix, and
  # ilariBase is also imported here. The module system deduplicates.

  kasper-idea =
    (wlib.evalModule {
      imports = [
        wlib.modules.default
        ilariBase
        ../../../../packages/kasper-idea.nix
      ];
      config = {
        drv.name = "kasper-idea";
        exePath = "bin/intellij-idea";
        binName = "kasper-idea";
      };
    }).config.wrap { inherit pkgs; };
in
{
  user.packages = [
    idea
    kasper-idea
    pkgs.webstorm
    pkgs.rust-rover
  ];
}
