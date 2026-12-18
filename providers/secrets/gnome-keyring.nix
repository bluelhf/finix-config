{ lib, osConfig, ... }:

let
  # Tied to this provider specifically, not the generic secret-service
  # capability: only gnome-keyring publishes GNOME_KEYRING_CONTROL.
  # Checked at system level (osConfig) because reading the user-level
  # `provided`/`byCapability` from inside a displaySession option recurses.
  secretServiceProviders = lib.attrByPath [
    "local"
    "capabilities"
    "byCapability"
    "secret-service"
  ] [ ] osConfig;
  isGnomeKeyring = lib.elem "gnome-keyring" secretServiceProviders;
in
{
  # pam_gnome_keyring (greeter PAM hooks in profiles/keyring.nix) starts and
  # unlocks gnome-keyring-daemon at login and publishes its control socket as
  # GNOME_KEYRING_CONTROL via the PAM environment, which greetd propagates to
  # the session. Forward it to the D-Bus activation environment so
  # D-Bus-activated secret clients attach to the unlocked daemon instead of
  # starting a second, locked one. XDG_RUNTIME_DIR is exported unconditionally
  # in the display-session contract.
  config.local.displaySession.exportedVariables = lib.mkIf isGnomeKeyring [
    "GNOME_KEYRING_CONTROL"
  ];
}
