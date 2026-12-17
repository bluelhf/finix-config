{ pkgs }:

let
  unwrapped = pkgs.libreoffice-stable-unwrapped;
  wrapped = pkgs.libreoffice-stable;

  registryOverlay = pkgs.runCommand "libreoffice-registry-overlay" { } ''
    mkdir -p $out
    ln -s ${unwrapped}/share/registry/* $out/
    install -Dm644 ${./defaults.xcu} $out/finix-defaults.xcu
  '';
in
pkgs.symlinkJoin {
  name = "libreoffice-bwrapped";
  paths = [ wrapped ];

  postBuild = ''
    rm $out/bin/soffice $out/bin/libreoffice
    cat > $out/bin/soffice <<'EOF'
    #!${pkgs.runtimeShell}
    exec ${pkgs.bubblewrap}/bin/bwrap \
      --ro-bind /nix /nix \
      --ro-bind /etc /etc \
      --dev-bind /dev /dev \
      --proc /proc \
      --tmpfs /tmp \
      --bind /home /home \
      --bind /run /run \
      --bind ${registryOverlay} ${unwrapped}/share/registry \
      -- ${wrapped}/bin/soffice "$@"
    EOF
    chmod +x $out/bin/soffice
    ln -s soffice $out/bin/libreoffice
  '';
}
