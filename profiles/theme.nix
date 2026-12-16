{ ... }:

{
  environment.variables.GSETTINGS_BACKEND = "keyfile";
  security.pam.environment.GSETTINGS_BACKEND.default = "keyfile";
}
