{ config, inputs, lib, pkgs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  ideaConfig = "JetBrains/IntelliJIdea${lib.versions.majorMinor pkgs.intellij-idea.version}";

  editorXml = pkgs.writeText "editor.xml" ''
    <application>
      <component name="EditorSettings">
        <option name="IS_WHEEL_FONT_CHANGE_ENABLED" value="true" />
      </component>
    </application>
  '';

  ideaSetup = ''
    _cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/${ideaConfig}/options"
    mkdir -p "$_cfg" "$HOME/.jdks"
    ln -sfn ${lib.escapeShellArg "${pkgs.jdk25}/lib/openjdk"} "$HOME/.jdks/jdk-25"
    [ -e "$_cfg/editor.xml" ] || install -m644 ${lib.escapeShellArg "${editorXml}"} "$_cfg/editor.xml"
  '';

  ideaBase = pkgs.jetbrains.plugins.addPlugins pkgs.intellij-idea [
    (pkgs.fetchurl {
      name = "testaustime-intellij-0.3.1.jar";
      url = "https://plugins.jetbrains.com/plugin/download?pluginId=19408&version=0.3.1";
      hash = "sha256-XUZA/u+PNGnh1c3UmDOts1lYHt9iihtJtWXgKXW+F2s=";
    })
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

  idea =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = ideaBase;
        exePath = "bin/intellij-idea";
        binName = "intellij-idea";
        runShell = [
          ideaSetup
          acpSetup
        ];
        filesToPatch = [ "share/applications/intellij-idea.desktop" ];
      };
    }).config.wrap { inherit pkgs; };

  astro = pkgs.fetchzip {
    url = "https://plugins.jetbrains.com/plugin/download?pluginId=20959&version=263.7307.101";
    extension = "zip";
    hash = "sha256-/jclQ+AFWs+5iQc2On8h4TJBG5Ql+9qtxCeClrGhvmk=";
  };

  astroVmOptions = pkgs.writeText "astro.vmoptions" ''
    -Didea.plugins.path=${astro}
  '';

  kasper-idea =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = ideaBase;
        drv.name = "kasper-idea";
        exePath = "bin/intellij-idea";
        binName = "kasper-idea";
        runShell = [
          ideaSetup
          acpSetup
        ];
        env."IDEA_VM_OPTIONS" = astroVmOptions;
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
