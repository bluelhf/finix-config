{ config, lib, pkgs, ... }:

let
  testaustimePluginXml = pkgs.writeText "TestausTimePlugin.xml" ''
    <application>
      <component name="fi.testaustime.plugin_intellij.configuration.TestausTimeSettingsState">
        <option name="authToken" value="@TESTAUSTIME_TOKEN@" />
      </component>
    </application>
  '';

  testaustimeConfigDirs = [
    "IntelliJIdea${lib.versions.majorMinor pkgs.intellij-idea.version}"
    "kasper-idea"
  ];
in
{
  imports = [
    ./wifi.nix
    ./vibe-cli.nix
    ./agy-cli.nix
  ];

  local.secrets.files = {
    ilari-password.file = ../../secrets/ilari-password.age;
    supersonic-password = {
      file = ../../secrets/supersonic-password.age;
      owner = "ilari";
    };
    aalto-login-password = {
      file = ../../secrets/aalto-login-password.age;
      owner = "ilari";
    };
    aalto-login-otp = {
      file = ../../secrets/aalto-login-otp.age;
      owner = "ilari";
    };
    testaustime.file = ../../secrets/testaustime.age;
  };

  local.secrets.templates = builtins.listToAttrs (map (dir: {
    name = "testaustime-${dir}";
    value = {
      source = testaustimePluginXml;
      replace."@TESTAUSTIME_TOKEN@" = "testaustime";
      path = "${config.users.users.ilari.home}/.config/JetBrains/${dir}/options/TestausTimePlugin.xml";
      owner = "ilari";
    };
  }) testaustimeConfigDirs);

  users.users.ilari = {
    isNormalUser = true;
    passwordFile = config.local.secrets.files.ilari-password.path;
  };

  local.users.ilari.imports = [
    ./home
    ./git.nix
  ];
}
