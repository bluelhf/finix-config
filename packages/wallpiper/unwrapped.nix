{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  wayland-scanner,
  dbus,
  vulkan-headers,
  vulkan-loader,
  wayland,
  wayland-protocols,
  libGL,
  libgbm,
  libx11,
  libxcb,
  libxrandr,
  portals ? [ "hyprland" "sway" "cosmic" "i3" ],
}:

let
  hasWaylandPortal = lib.any (p: lib.elem p [ "hyprland" "sway" "cosmic" ]) portals;
  hasI3Portal = lib.elem "i3" portals;
in
stdenv.mkDerivation rec {
  pname = "wallpiper";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "ejalxndr";
    repo = "wallpiper";
    rev = "v${version}";
    hash = "sha256-/VMpQ2qK8MHDATAQoI//8vC6hTxvETjWxxL2ltS6MO0=";
  };

  patches = [
    ./rebind-channel.patch
    ./preserve-winedlloverrides.patch
    ./wine-dll-redirect.patch
    ./steam-client-path.patch
  ];

  nativeBuildInputs = [
    pkg-config
  ] ++ lib.optional hasWaylandPortal wayland-scanner;

  buildInputs = [
    dbus
    vulkan-headers
    vulkan-loader
  ]
  ++ lib.optionals hasWaylandPortal [
    wayland
    wayland-protocols
    libGL
    libgbm
    libx11
    libxrandr
  ]
  ++ lib.optional hasI3Portal libxcb;

  buildPhase = ''
    runHook preBuild
    make build-core ${lib.concatMapStringsSep " " (p: "build-${p}") portals}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 build/release/wallpiperd "$out/lib/wallpiper/wallpiperd"
    install -Dm755 build/release/wallpiperctl "$out/lib/wallpiper/wallpiperctl"
    install -Dm755 build/release/libwallpiper-preload.so "$out/lib/wallpiper/libwallpiper-preload.so"
    install -Dm755 build/release/libVkLayer_wallpiper_capture.so "$out/lib/wallpiper/libVkLayer_wallpiper_capture.so"
    install -Dm644 build/release/dwmapi.dll "$out/lib/wallpiper/dwmapi.dll"
    for portal in ${lib.concatStringsSep " " portals}; do
      install -Dm755 "build/release/wallpiper-portal-$portal" "$out/lib/wallpiper/wallpiper-portal-$portal"
    done
    mkdir -p "$out/bin"
    ln -s "$out/lib/wallpiper/wallpiperd" "$out/bin/wallpiperd"
    ln -s "$out/lib/wallpiper/wallpiperctl" "$out/bin/wallpiperctl"
    runHook postInstall
  '';

  meta = {
    description = "Translation layer for Wallpaper Engine on Linux";
    homepage = "https://github.com/ejalxndr/wallpiper";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "wallpiperd";
  };
}
