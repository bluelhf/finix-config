{ config, lib, ... }:

let
  cfg = config.local.secrets;

  hasCustomOwnership = lib.any (
    s: s.owner != "root" || s.group != "root" || s.mode != "0600"
  ) (lib.attrValues cfg.files ++ lib.attrValues cfg.templates);

  missingTemplateSecrets = lib.concatLists (
    lib.mapAttrsToList (
      templateName: template:
      map (secretName: { inherit templateName secretName; }) (
        lib.filter (secretName: !(cfg.files ? ${secretName})) (
          lib.unique (lib.attrValues template.replace)
        )
      )
    ) cfg.templates
  );
in
{
  options.local.secrets = {
    backend = lib.mkOption {
      type = lib.types.enum [ "none" ];
      default = "none";
      description = "Selected backend implementing secrets decryption and templating";
    };

    supportedFeatures = {
      templates = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend supports rendering secret templates";
      };

      fileOwnership = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether the selected backend supports per-secret owner, group, and mode";
      };
    };

    identity = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Path to the host decryption identity, provisioned out of band";
    };

    files = lib.mkOption {
      type =
        with lib.types;
        attrsOf (
          submodule (
            { name, ... }:
            {
              options = {
                file = lib.mkOption {
                  type = path;
                  description = "Encrypted secret file";
                };

                path = lib.mkOption {
                  type = str;
                  default = "/run/secrets/${name}";
                  description = "Where the decrypted file is written on activation";
                };

                owner = lib.mkOption {
                  type = str;
                  default = "root";
                  description = "Owner of the decrypted secret file";
                };

                group = lib.mkOption {
                  type = str;
                  default = "root";
                  description = "Group of the decrypted secret file";
                };

                mode = lib.mkOption {
                  type = str;
                  default = "0600";
                  description = "Permissions of the decrypted secret file";
                };
              };
            }
          )
        );
      default = { };
      example.ilari-password.file = ../secrets/ilari-password.age;
      description = "Secrets decrypted on activation";
    };

    templates = lib.mkOption {
      type =
        with lib.types;
        attrsOf (
          submodule {
            options = {
              source = lib.mkOption {
                type = path;
                description = "File containing placeholders";
              };

              replace = lib.mkOption {
                type = attrsOf str;
                default = { };
                example."@password@" = "wifi-eduroam";
                description = "Mapping from placeholder to the name of the secret in local.secrets.files";
              };

              format = lib.mkOption {
                type = lib.types.enum [ "raw" "json" ];
                default = "raw";
                description = ''
                  How placeholders are substituted: "raw" is literal shell-style
                  substitution; "json" JSON-encodes secret values safely, for
                  templates that are JSON documents with placeholder strings
                '';
              };

              path = lib.mkOption {
                type = str;
                description = "Where the rendered file is written on activation";
              };

              owner = lib.mkOption {
                type = str;
                default = "root";
                description = "Owner of the rendered file";
              };

              group = lib.mkOption {
                type = str;
                default = "root";
                description = "Group of the rendered file";
              };

              mode = lib.mkOption {
                type = str;
                default = "0600";
                description = "Permissions of the rendered file";
              };
            };
          }
        );
      default = { };
      description = "Files with secrets substituted in on activation";
    };
  };

  config.assertions =
    [
      {
        assertion = (cfg.files == { } && cfg.templates == { }) || cfg.backend != "none";
        message = "secrets: files or templates are declared, but local.secrets.backend is 'none'";
      }
      {
        assertion = cfg.templates == { } || cfg.supportedFeatures.templates;
        message = "secrets: templates are declared, but backend '${cfg.backend}' does not support templates";
      }
      {
        assertion = !hasCustomOwnership || cfg.supportedFeatures.fileOwnership;
        message = "secrets: custom file ownership/mode is configured, but backend '${cfg.backend}' does not support fileOwnership";
      }
    ]
    ++ map (
      { templateName, secretName }:
      {
        assertion = false;
        message = "secrets: template '${templateName}' references undefined secret '${secretName}'";
      }
    ) missingTemplateSecrets;
}
