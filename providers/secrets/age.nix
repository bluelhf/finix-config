{ config, lib, pkgs, ... }:

let
  cfg = config.local.secrets;
  age = "${pkgs.age}/bin/age";

  decrypt = _: secret: ''
    ${age} -d -i ${lib.escapeShellArg cfg.identity} -o ${lib.escapeShellArg secret.path} ${secret.file}
  '';

  applyOwnership = _: secret: ''
    chown ${lib.escapeShellArg "${secret.owner}:${secret.group}"} ${lib.escapeShellArg secret.path}
    chmod ${lib.escapeShellArg secret.mode} ${lib.escapeShellArg secret.path}
  '';

  # raw: literal substitution (legacy behavior). json: replace any string
  # value equal to the placeholder via jq, so arbitrary secret bytes are
  # JSON-encoded safely.
  # Rendering runs after users exist, so parent dirs are created directly
  # with the secret's ownership (install -d only affects dirs it creates;
  # pre-existing, possibly deliberately root-owned, dirs are left alone).
  render =
    _: template:
    let
      ownerGroup = lib.escapeShellArg "${template.owner}:${template.group}";
    in
    ''
      install -d -o ${lib.escapeShellArg template.owner} -g ${lib.escapeShellArg template.group} -m 0711 "${dirOf template.path}"
      content=$(cat ${template.source})
      ${
        if template.format == "json" then
          lib.concatStringsSep "\n" (
            lib.mapAttrsToList (placeholder: name: ''
              secret=$(cat ${cfg.files.${name}.path})
              content=$(${pkgs.jq}/bin/jq --arg p ${lib.escapeShellArg placeholder} --arg v "$secret" \
                'walk(if type == "string" and . == $p then $v else . end)' <<< "$content")
            '') template.replace
          )
        else
          lib.concatStringsSep "\n" (
            lib.mapAttrsToList (placeholder: name: ''
              secret=$(cat ${cfg.files.${name}.path})
              content="''${content//${placeholder}/"$secret"}"
            '') template.replace
          )
      }
      printf '%s\n' "$content" > ${lib.escapeShellArg template.path}
      chown ${ownerGroup} ${lib.escapeShellArg template.path}
      chmod ${lib.escapeShellArg template.mode} ${lib.escapeShellArg template.path}
    '';
in
{
  options.local.secrets.backend = lib.mkOption {
    type = lib.types.enum [ "age" ];
  };

  config = lib.mkMerge [
    {
      local.secrets.backend = lib.mkDefault "age";
    }

    (lib.mkIf (cfg.backend == "age") {
      local.secrets = {
        supportedFeatures = {
          templates = true;
          fileOwnership = true;
        };
        identity = lib.mkDefault "/var/lib/secrets/key.txt";
      };

      assertions = [
        {
          assertion = cfg.files == { } || cfg.identity != null;
          message = "secrets(age): local.secrets.files is non-empty, but local.secrets.identity is null";
        }
      ];

      system.activation.scripts = {
        # decrypt early: users are created from decrypted passwordFiles
        secrets = {
          deps = [ "specialfs" ];
          text = ''
            (
              umask 077
              mkdir -p /run/secrets
              chmod 0711 /run/secrets
              ${lib.concatMapAttrsStringSep "" decrypt cfg.files}
            )
          '';
        };

        users.deps = [ "secrets" ];

        # render templates and fix ownership after users exist
        secrets-permissions = {
          deps = [ "secrets" "users" ];
          text = ''
            umask 077
            ${lib.concatMapAttrsStringSep "" render cfg.templates}
            ${lib.concatMapAttrsStringSep "" applyOwnership cfg.files}
          '';
        };
      };
    })
  ];
}
