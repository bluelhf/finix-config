{ config, lib, pkgs, ... }:

let
  aaltoLoginId = "aaltologin@local";

  usersWithAaltoLogin = lib.filterAttrs (
    _: u: (u.local.browser.backends.firefox.enable or false) && (u.local.browser.extensions.aaltoLogin.enable or false)
  ) config.local.users;
in
{
  config.local.secrets.templates = lib.listToAttrs (
    lib.mapAttrsToList (
      name: u:
      let
        al = u.local.browser.extensions.aaltoLogin;
        manifest = pkgs.writeText "aalto-login-managed-storage-${name}.json" (
          builtins.toJSON {
            name = aaltoLoginId;
            description = "Aalto login credentials";
            type = "storage";
            data = {
              username = al.username;
              password = "@password@";
              totpKey = "@totpKey@";
            };
          }
        );
      in
      lib.nameValuePair "aalto-login-managed-storage-${name}" {
        source = manifest;
        format = "json";
        replace = {
          "@password@" = al.passwordSecret;
          "@totpKey@" = al.otpSecret;
        };
        path = "${u.user.homeDirectory}/.mozilla/managed-storage/${aaltoLoginId}.json";
        owner = name;
        mode = "0600";
      }
    ) usersWithAaltoLogin
  );
}
