{ pkgs }:

let
  unwrapped = pkgs.libreoffice-stable-unwrapped.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      install -Dm644 ${./defaults.xcu} "$out/share/registry/finix-defaults.xcu"
    '';
  });
in
pkgs.libreoffice-stable.override { inherit unwrapped; }
