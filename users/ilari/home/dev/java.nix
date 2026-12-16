{ pkgs, ... }:

{
  user = {
    packages = [
      pkgs.jdk25
      (pkgs.maven.override { jdk_headless = pkgs.jdk25_headless; })
    ];
    sessionVariables.JAVA_HOME = "${pkgs.jdk25}/lib/openjdk";
  };
}
