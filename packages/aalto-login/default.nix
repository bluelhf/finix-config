{ pkgs, ... }:

# Repacks the vendored unofficial Aalto Login XPI with managed-storage.patch
# applied: credential reads prefer browser.storage.managed (enterprise
# "3rdparty" policy) over browser.storage.local, so no storage seeding is
# needed. The Mozilla signature is stripped with META-INF, so the result is
# unsigned and requires xpinstall.signatures.required=false (default in
# Developer Edition).
pkgs.runCommand "unofficial_aalto_login-patched-1.0.6.xpi"
  {
    nativeBuildInputs = [
      pkgs.unzip
      pkgs.zip
      pkgs.diffutils
    ];
  }
  ''
    mkdir work
    cd work
    unzip -q ${./unofficial_aalto_login-1.0.6.xpi}
    rm -rf META-INF
    patch -p1 < ${./managed-storage.patch}
    zip -q -r -X "$out" .
  ''
