{ config, inputs, lib, pkgs, ... }:

let
  wlib = inputs.nix-wrapper-modules.lib;
  ideaConfig = "JetBrains/IntelliJIdea${lib.versions.majorMinor pkgs.intellij-idea.version}";
  kasperConfig = "JetBrains/kasper-idea";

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

  ideaSetup = jdkSetup + seedOptions ideaConfig;
  kasperSetup = jdkSetup + seedOptions kasperConfig;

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

  android = pkgs.fetchzip {
    url = "https://plugins.jetbrains.com/plugin/download?updateId=1227524";
    extension = "zip";
    hash = "sha256-1iTD5UZHKmOO07/yygfoDE3nMcPaW8Zo0qZf+mc4K4g=";
  };

  protobuf = pkgs.fetchzip {
    url = "https://plugins.jetbrains.com/plugin/download?pluginId=14004&version=263.7307.101";
    extension = "zip";
    hash = "sha256-Is6H8gGx//edCFII6SasvZH2mj4CQZgu6NrmlG/FCHQ=";
  };

  kasperPlugins = pkgs.linkFarm "kasper-idea-plugins" [
    { name = "astro"; path = astro; }
    { name = "android"; path = android; }
    { name = "protobuf"; path = protobuf; }
  ];

  kasperShell = pkgs.writeShellScriptBin "bash" ''
    d=$PWD
    while [ "$d" != / ]; do
      if [ -e "$d/flake.nix" ]; then
        exec ${pkgs.nix}/bin/nix develop "$d" -c ${pkgs.bashInteractive}/bin/bash "$@"
      elif [ -e "$d/shell.nix" ] || [ -e "$d/default.nix" ]; then
        cd "$d"
        exec ${pkgs.nix}/bin/nix-shell
      fi
      d=$(dirname "$d")
    done
    exec ${pkgs.bashInteractive}/bin/bash "$@"
  '';

  kasperVmOptions = pkgs.writeText "kasper-idea.vmoptions" ''
    -Didea.plugins.path=${kasperPlugins}
    -Didea.config.path=${config.user.homeDirectory}/.config/JetBrains/kasper-idea
    -Didea.system.path=${config.user.homeDirectory}/.cache/JetBrains/kasper-idea
    -Didea.log.path=${config.user.homeDirectory}/.cache/JetBrains/kasper-idea/log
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
          kasperSetup
          acpSetup
        ];
        env."IDEA_VM_OPTIONS" = kasperVmOptions;
        env."JAVA_HOME" = "${pkgs.jdk21}/lib/openjdk";
        env."SHELL" = "${kasperShell}/bin/bash";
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
