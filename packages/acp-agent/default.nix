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
  registry = fetchurl {
    name = "agent-client-protocol-registry.json";
    url = "https://cdn.agentclientprotocol.com/registry/v1/latest/registry.json";
    hash = "sha256-PELlflismR7cxTGVsIHCl4jc2zy0LILELC4MRjm9d50=";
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
