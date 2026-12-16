{ config, lib, pkgs, inputs, osConfig, ... }:

let
  cfg = config.local.musicPlayer;
  wlib = inputs.nix-wrapper-modules.lib;
  enabled = cfg.backends.supersonic.enable or false;
  hasPasswordFile = lib.any (s: s.passwordFile != null) (lib.attrValues cfg.servers);
  hasSecretService =
    lib.elem "secret-service" config.local.capabilities.provided
    || lib.elem "secret-service" (lib.attrByPath [ "local" "capabilities" "provided" ] [ ] osConfig);

  mkUuid =
    seed:
    let
      h = builtins.hashString "sha256" seed;
    in
    "${builtins.substring 0 8 h}-${builtins.substring 8 4 h}-5${builtins.substring 13 3 h}-8${builtins.substring 17 3 h}-${builtins.substring 20 12 h}";

  protocolMap = {
    subsonic = "Subsonic";
    jellyfin = "Jellyfin";
  };

  serversSpec = pkgs.writeText "supersonic-servers.json" (
    builtins.toJSON (
      lib.mapAttrsToList (name: srv: {
        id = mkUuid "supersonic-server:${name}";
        nickname = srv.displayName;
        serverType = protocolMap.${srv.protocol};
        hostname = srv.url;
        altHostname = if srv.altUrl != null then srv.altUrl else "";
        username = srv.username;
        passwordFile = srv.passwordFile;
        default = srv.default;
      }) cfg.servers
    )
  );

  python = pkgs.python3.withPackages (ps: [ ps.tomlkit ]);
  secretTool = lib.getExe' pkgs.libsecret "secret-tool";

  setupScript = pkgs.writeScriptBin "supersonic-setup" ''
    #!${lib.getExe python}
    import json, os, subprocess, tempfile
    from pathlib import Path
    import tomlkit

    servers = json.loads(Path(${builtins.toJSON "${serversSpec}"}).read_text())
    if not servers:
        raise SystemExit(0)

    config_home = Path(os.environ.get("XDG_CONFIG_HOME") or (Path.home() / ".config"))
    conf_dir = config_home / "supersonic"
    conf_dir.mkdir(parents=True, exist_ok=True)
    conf_file = conf_dir / "config.toml"

    original = conf_file.read_text() if conf_file.exists() else ""
    doc = tomlkit.parse(original) if original else tomlkit.document()

    existing = list(doc.get("Servers", []))
    by_id = {s.get("ID"): s for s in existing if isinstance(s, dict) and "ID" in s}
    has_default = any(s["default"] for s in servers)

    if has_default:
        for s in existing:
            if isinstance(s, dict):
                s["Default"] = False

    for srv in servers:
        entry = by_id.get(srv["id"])
        if entry is None:
            entry = tomlkit.table()
            existing.append(entry)
            by_id[srv["id"]] = entry
        entry["ID"] = srv["id"]
        entry["Nickname"] = srv["nickname"]
        entry["ServerType"] = srv["serverType"]
        entry["Hostname"] = srv["hostname"]
        entry["AltHostname"] = srv["altHostname"]
        entry["Username"] = srv["username"]
        entry["Default"] = srv["default"]

    aot = tomlkit.aot()
    for s in existing:
        aot.append(s)
    doc["Servers"] = aot

    rendered = tomlkit.dumps(doc)
    if rendered != original:
        fd, tmp = tempfile.mkstemp(dir=conf_dir, prefix=".config.toml.")
        try:
            with os.fdopen(fd, "w") as f:
                f.write(rendered)
            os.replace(tmp, conf_file)
        except Exception:
            os.unlink(tmp)
            raise

    secret_tool = ${builtins.toJSON secretTool}
    for srv in servers:
        pw_file = srv["passwordFile"]
        if not pw_file or not os.access(pw_file, os.R_OK):
            continue
        pw = Path(pw_file).read_text().rstrip("\r\n")
        lookup = subprocess.run(
            [secret_tool, "lookup", "service", "supersonic", "username", srv["id"]],
            capture_output=True,
            text=True,
        )
        if lookup.returncode == 0 and lookup.stdout == pw:
            continue
        subprocess.run(
            [
                secret_tool, "store",
                "--label", f"Password for '{srv['id']}' on 'supersonic'",
                "service", "supersonic",
                "username", srv["id"],
            ],
            input=pw,
            text=True,
            check=False,
        )
  '';

  supersonic =
    (wlib.evalModule {
      imports = [ wlib.modules.default ];
      config = {
        package = pkgs.supersonic;
        runShell = [ (lib.getExe setupScript) ];
        filesToPatch = [ "share/applications/supersonic.desktop" ];
      };
    }).config.wrap { inherit pkgs; };
in
{
  config = lib.mkMerge [
    {
      local.musicPlayer.backends.supersonic = {
        enable = lib.mkDefault true;
        supportedFeatures = {
          subsonic = true;
          jellyfin = true;
          passwordFile = true;
        };
      };
    }

    (lib.mkIf enabled {
      assertions = [
        {
          assertion = !hasPasswordFile || hasSecretService;
          message = "musicPlayer(supersonic): passwordFile requires a 'secret-service' capability";
        }
      ];

      user.packages = [ supersonic ];
    })
  ];
}
