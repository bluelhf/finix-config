{
  pkgs,
  inputs,
  lib,
  ...
}:

let
  wlib = inputs.nix-wrapper-modules.lib;

  kasperConfig = "kasper-idea";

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

  terminalXml = pkgs.writeText "terminal-local.xml" ''
    <application>
      <component name="TerminalLocalOptions">
        <option name="shellPath" value="${kasperShell}/bin/bash" />
      </component>
    </application>
  '';

  seedOptions = ''
    _cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/JetBrains/${kasperConfig}/options"
    mkdir -p "$_cfg"
    install -m644 ${lib.escapeShellArg "${editorXml}"} "$_cfg/editor.xml"
    install -m644 ${lib.escapeShellArg "${editorFontXml}"} "$_cfg/editor-font.xml"
    install -m644 ${lib.escapeShellArg "${terminalXml}"} "$_cfg/terminal-local.xml"
  '';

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
        exec ${pkgs.nix}/bin/nix develop "$d" -c \
          ${pkgs.coreutils}/bin/env SHELL=${pkgs.bashInteractive}/bin/bash \
          ${pkgs.bashInteractive}/bin/bash "$@"
      elif [ -e "$d/shell.nix" ] || [ -e "$d/default.nix" ]; then
        cd "$d"
        export SHELL=${pkgs.bashInteractive}/bin/bash
        exec ${pkgs.nix}/bin/nix-shell
      fi
      d=$(dirname "$d")
    done
    export SHELL=${pkgs.bashInteractive}/bin/bash
    exec ${pkgs.bashInteractive}/bin/bash "$@"
  '';

  vmoptionsSetup = ''
    _vmoptions="$HOME/.cache/JetBrains/kasper-idea/kasper-idea.vmoptions"
    mkdir -p "$(dirname "$_vmoptions")"
    printf '%s\n' \
      "-Didea.plugins.path=${kasperPlugins}" \
      "-Didea.config.path=$HOME/.config/JetBrains/kasper-idea" \
      "-Didea.system.path=$HOME/.cache/JetBrains/kasper-idea" \
      "-Didea.log.path=$HOME/.cache/JetBrains/kasper-idea/log" \
      > "$_vmoptions"
    export IDEA_VM_OPTIONS="$_vmoptions"
  '';
in
{
  imports = [ ./agentic-idea.nix ];

  config = {
    runShell = lib.mkAfter [
      seedOptions
      vmoptionsSetup
    ];
    env."JAVA_HOME" = lib.mkDefault "${pkgs.jdk21}/lib/openjdk";
  };
}
