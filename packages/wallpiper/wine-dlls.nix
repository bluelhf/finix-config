{
  lib,
  stdenv,
  wineWow64Packages,
  pkgsCross,
  bison,
  flex,
  perl,
  pkg-config,
}:

stdenv.mkDerivation {
  pname = "wallpiper-wine-dlls";
  version = wineWow64Packages.stable.version;

  src = wineWow64Packages.stable.src;

  patches = [
    ./mfmediaengine-d3d11-format-conversion.patch
    ./mfmediaengine-loop.patch
    ./mfplat-media-source-ex.patch
    ./userenv-appcontainer.patch
  ];

  nativeBuildInputs = [
    bison
    flex
    perl
    pkg-config
    pkgsCross.mingw-msvcrt-x86_64.buildPackages.gcc
    pkgsCross.mingw-msvcrt-x86_64.buildPackages.binutils
  ];

  hardeningDisable = [ "all" ];

  configureFlags = [
    "--enable-archs=x86_64"
    "--without-x"
    "--without-freetype"
    "--without-wayland"
    "--without-vulkan"
    "--without-alsa"
    "--without-capi"
    "--without-cups"
    "--without-dbus"
    "--without-fontconfig"
    "--without-gettext"
    "--without-gphoto"
    "--without-gnutls"
    "--without-gssapi"
    "--without-gstreamer"
    "--without-krb5"
    "--without-netapi"
    "--without-opencl"
    "--without-opengl"
    "--without-oss"
    "--without-pcap"
    "--without-pcsclite"
    "--without-pulse"
    "--without-sane"
    "--without-sdl"
    "--without-udev"
    "--without-unwind"
    "--without-usb"
    "--without-v4l2"
  ];

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      dlls/mfmediaengine/x86_64-windows/mfmediaengine.dll \
      dlls/mfplat/x86_64-windows/mfplat.dll \
      dlls/userenv/x86_64-windows/userenv.dll
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/wine/x86_64-windows"
    for dll in mfmediaengine mfplat userenv; do
      install -Dm755 "dlls/$dll/x86_64-windows/$dll.dll" \
        "$out/lib/wine/x86_64-windows/$dll.dll"
    done
    runHook postInstall
  '';

  meta = {
    description = "Patched Wine 11.0 PE DLLs for wallpiper";
    license = lib.licenses.lgpl21Plus;
    platforms = [ "x86_64-linux" ];
  };
}
