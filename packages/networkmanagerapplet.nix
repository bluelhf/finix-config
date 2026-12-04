{ lib, networkmanagerapplet, libayatana-appindicator }:

networkmanagerapplet.overrideAttrs (old: {
  mesonFlags = (lib.remove "-Dappindicator=yes" (old.mesonFlags or [ ])) ++ [
    "-Dappindicator=no"
  ];
  buildInputs = lib.remove libayatana-appindicator (old.buildInputs or [ ]);
})
