{ pkgs, ... }:

{
  user = {
    packages = with pkgs; [
      rustc
      cargo
      clippy
      rustfmt
      rust-analyzer
      gcc
      (callPackage ../../../../packages/runzip.nix { })
    ];
    sessionVariables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };
}
