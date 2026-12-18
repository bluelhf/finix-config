{
  agentId,
  registry,
  bash,
  bzip2,
  coreutils,
  gnutar,
  gzip,
  unzip,
}:

let
  tools = builtins.storePath;

  index = builtins.fromJSON (builtins.readFile (tools registry));

  agent = builtins.head (
    builtins.filter (a: a.id == agentId) index.agents
  );

  platform = agent.distribution.binary."linux-x86_64";

  archive = derivation {
    name = "${agentId}-${agent.version}-linux-x86_64";
    system = "builtin";
    builder = "builtin:fetchurl";
    url = platform.archive;
    outputHashMode = "flat";
    outputHashAlgo = "sha256";
    outputHash = platform.sha256;
  };

  main = builtins.replaceStrings [ "./" ] [ "" ] platform.cmd;
in
derivation {
  name = agentId;
  system = builtins.currentSystem;
  builder = "${tools bash}/bin/bash";
  PATH = "${tools coreutils}/bin:${tools unzip}/bin:${tools gnutar}/bin:${tools gzip}/bin:${tools bzip2}/bin";

  src = archive;

  args = [
    "-euc"
    ''
      mkdir -p "$out/libexec/agent"
      unzip -q "$src" -d "$out/libexec/agent" || tar -xf "$src" -C "$out/libexec/agent"
      chmod -R u+rwX "$out/libexec/agent"
      main="${main}"
      [ -f "$out/libexec/agent/$main" ] || { echo "archive has no $main" >&2; exit 1; }
      chmod u+x "$out/libexec/agent/$main"
      mkdir -p "$out/bin"
      ln -s "../libexec/agent/$main" "$out/bin/${agentId}"
    ''
  ];
}
