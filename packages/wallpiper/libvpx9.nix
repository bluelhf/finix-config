{
  libvpx,
  fetchFromGitHub,
}:

let
  base = libvpx.override {
    examplesSupport = false;
    webmIOSupport = false;
    libyuvSupport = false;
    unitTestsSupport = false;
  };
in
base.overrideAttrs (old: rec {
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "webmproject";
    repo = "libvpx";
    rev = "v${version}";
    hash = "sha256-ewkx1okhpa05jn4DyN8pkl6UJoz4Ymw4jRe6GN1lWuA=";
  };

  preConfigure = "export LD=gcc";
  outputs = [ "out" ];
  postInstall = "";
})
