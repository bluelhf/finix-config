{
  agentId,
  bash,
  bzip2,
  coreutils,
  fetchurl,
  gnutar,
  gzip,
  nix,
  runCommand,
  unzip,
}:

let
  registryTag = "v2026.12.18-4a648bf";
  registry = fetchurl {
    name = "agent-client-protocol-registry.json";
    url = "https://github.com/agentclientprotocol/registry/releases/download/${registryTag}/registry.json";
    hash = "sha256-oz85SzRmkcmjO9knKxmji+O37c+eGK+b4hSzWYoN6mg=";
  };

  agentDrv =
    runCommand "${agentId}.drv"
      {
        __contentAddressed = true;
        outputHashMode = "text";
        outputHashAlgo = "sha256";
        requiredSystemFeatures = [ "recursive-nix" ];
        nativeBuildInputs = [ nix ];
      }
      ''
        export HOME=$TMPDIR
        drv=$(nix-instantiate ${./agent.nix} \
          --argstr agentId ${agentId} \
          --argstr registry ${registry} \
          --argstr bash ${bash} \
          --argstr bzip2 ${bzip2} \
          --argstr coreutils ${coreutils} \
          --argstr gnutar ${gnutar} \
          --argstr gzip ${gzip} \
          --argstr unzip ${unzip})
        cp "$drv" $out
      '';
in
builtins.outputOf agentDrv.outPath "out"
