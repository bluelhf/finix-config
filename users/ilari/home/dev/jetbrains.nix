{ inputs, lib, pkgs, ... }:

let
  ideaConfig = "JetBrains/IntelliJIdea${lib.versions.majorMinor pkgs.intellij-idea.version}";

  idea = pkgs.jetbrains.plugins.addPlugins pkgs.intellij-idea [
    (pkgs.fetchurl {
      name = "testaustime-intellij-0.3.1.jar";
      url = "https://plugins.jetbrains.com/plugin/download?pluginId=19408&version=0.3.1";
      hash = "sha256-XUZA/u+PNGnh1c3UmDOts1lYHt9iihtJtWXgKXW+F2s=";
    })
  ];

  # astro plugin version must match the intellij-idea build
  astro = pkgs.fetchzip {
    url = "https://plugins.jetbrains.com/plugin/download?pluginId=20959&version=263.7307.101";
    extension = "zip";
    hash = "sha256-/jclQ+AFWs+5iQc2On8h4TJBG5Ql+9qtxCeClrGhvmk=";
  };

  astroVmOptions = pkgs.writeText "astro.vmoptions" ''
    -Didea.plugins.path=${astro}
  '';

  kasper-idea =
    (inputs.nix-wrapper-modules.lib.evalModule (
      { wlib, ... }:
      {
        imports = [ wlib.modules.constructFiles wlib.modules.makeWrapper wlib.modules.stdenvPhases ];
        config = {
          package = idea;
          drv.name = "kasper-idea";
          exePath = "bin/intellij-idea";
          binName = "kasper-idea";
          wrapperImplementation = "binary";
          env."IDEA_VM_OPTIONS" = astroVmOptions;
        };
      }
    )).config.wrap { pkgs = pkgs; };
in
{
  # unfree so these have to be explicitly allowed in flake.nix
  home.packages = [
    idea
    kasper-idea
    pkgs.webstorm
    pkgs.rust-rover
  ];

  xdg.configFile."${ideaConfig}/options/editor.xml".text = ''
    <application>
      <component name="EditorSettings">
        <!-- change font size with ctrl + mouse wheel -->
        <option name="IS_WHEEL_FONT_CHANGE_ENABLED" value="true" />
      </component>
    </application>
  '';
}
