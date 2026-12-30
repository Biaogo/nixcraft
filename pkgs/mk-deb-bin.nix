# Shared builder for prebuilt *.deb desktop apps (Tauri + WebKitGTK).
# Upstream ships a Debian package whose payload is a plain FHS tree:
#   usr/bin/*, usr/lib/<Product Name>/{resources,gstreamer-1.0}, usr/share/{applications,icons}
# The builder unpacks the .deb, installs that tree under $out and patches the
# ELF binaries with autoPatchelfHook + wrapGAppsHook3.
{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  autoAddDriverRunpath,
  wrapGAppsHook3,
  gtk3,
  gdk-pixbuf,
  cairo,
  glib,
  dbus,
  webkitgtk_4_1,
  libsoup_3,
  alsa-lib,
  libx11,
  libxcb,
  libxkbcommon,
  wayland,
  vulkan-loader,
  libglvnd,
  fontconfig,
  openssl,
  zlib,
  zstd,
  libayatana-appindicator,
  gst_all_1,
}:

{
  pname,
  repo,
  version,
  description,
  homepage ? "https://github.com/${repo}",
  license ? "gpl3",
  mainProgram ? pname,
  url,
  hash,
  platforms ? [ stdenv.hostPlatform.system ],
}:

let
  runtimeLibs = [
    gtk3
    gdk-pixbuf
    cairo
    glib
    dbus
    webkitgtk_4_1
    libsoup_3
    alsa-lib
    libx11
    libxcb
    libxkbcommon
    wayland
    vulkan-loader
    libglvnd
    fontconfig
    libayatana-appindicator
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav
  ];
  licenseMap = {
    gpl3 = lib.licenses.gpl3Only;
    gpl3Plus = lib.licenses.gpl3Plus;
    mit = lib.licenses.mit;
    asl20 = lib.licenses.asl20;
  };
in
stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    inherit url hash;
  };

  strictDeps = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    autoAddDriverRunpath
    wrapGAppsHook3
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    openssl
    zlib
    zstd
  ]
  ++ runtimeLibs;

  # Libraries loaded via dlopen (tray, gstreamer, webkit) live in ELF RUNPATH
  # instead of LD_LIBRARY_PATH so child processes are not polluted.
  runtimeDependencies = map lib.getLib runtimeLibs;

  unpackPhase = ''
    runHook preUnpack
    mkdir -p source
    dpkg-deb -x "$src" source
    runHook postUnpack
  '';

  sourceRoot = "source";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    for dir in bin lib share; do
      if [ -d "usr/$dir" ]; then
        cp -a "usr/$dir" "$out/"
      fi
    done

    if [ -d "$out/bin" ]; then
      chmod +x "$out"/bin/*
    fi

    if [ -d "$out/share/applications" ]; then
      for f in "$out"/share/applications/*.desktop; do
        [ -f "$f" ] || continue
        substituteInPlace "$f" --replace-quiet "Exec=/usr/bin/" "Exec="
      done
      # A single desktop entry is renamed after the main program so that
      # x-scheme-handler deep links (which look up <mainProgram>.desktop) work.
      set -- "$out"/share/applications/*.desktop
      if [ "$#" -eq 1 ] && [ -f "$1" ] && [ "$(basename "$1")" != "${mainProgram}.desktop" ]; then
        mv "$1" "$out/share/applications/${mainProgram}.desktop"
      fi
    fi

    runHook postInstall
  '';

  postFixup = ''
    # Only the GUI entry point is wrapped; the sidecar core and the service
    # helpers are executed as-is (and must stay real ELF files).
    wrapGApp "$out/bin/${mainProgram}"
  '';

  passthru = {
    inherit runtimeLibs;
  };

  meta = {
    inherit
      description
      homepage
      mainProgram
      platforms
      ;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = licenseMap.${license} or licenseMap.gpl3;
  };
}
