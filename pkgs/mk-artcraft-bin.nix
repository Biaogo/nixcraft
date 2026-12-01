# Prebuilt Linux tarball builder for ArtCraft (Tauri + WebKitGTK desktop IDE).
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  autoAddDriverRunpath,
  wrapGAppsHook3,
  cargo-tauri,
  zlib,
  zstd,
  libgit2,
  openssl,
  sqlite,
  dbus,
  alsa-lib,
  gtk3,
  cairo,
  gdk-pixbuf,
  glib,
  glib-networking,
  pango,
  libsoup_3,
  webkitgtk_4_1,
  libappindicator-gtk3,
  libayatana-appindicator,
  librsvg,
  xdotool,
  wayland,
  libxkbcommon,
  libx11,
  vulkan-loader,
  libglvnd,
  gst_all_1,
}:

{
  pname ? "artcraft",
  repo ? "storytold/artcraft",
  version,
  description ? "IDE for interactive AI image and video creation",
  homepage ? "https://getartcraft.com",
  license ? "mit",
  mainProgram ? "artcraft",
  url,
  hash,
  platforms ? [ stdenv.hostPlatform.system ],
}:

let
  gstPlugins = [
    cargo-tauri.gst-plugin
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav
  ];
  runtimeLibs = [
    glib-networking
    webkitgtk_4_1
    libappindicator-gtk3
    libayatana-appindicator
    librsvg
    xdotool
    wayland
    libxkbcommon
    libx11
    vulkan-loader
    libglvnd
    dbus
    alsa-lib
  ];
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

  nativeBuildInputs = [
    autoPatchelfHook
    autoAddDriverRunpath
    wrapGAppsHook3
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    openssl
    sqlite
    zlib
    zstd
    libgit2
    dbus
    alsa-lib
    gtk3
    cairo
    gdk-pixbuf
    glib
    glib-networking
    pango
    libsoup_3
    webkitgtk_4_1
    libappindicator-gtk3
    libayatana-appindicator
    librsvg
    xdotool
    wayland
    libxkbcommon
    libx11
    vulkan-loader
    libglvnd
  ]
  ++ gstPlugins;

  runtimeDependencies = map lib.getLib runtimeLibs;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    for dir in bin lib share; do
      if [ -d "$dir" ]; then
        cp -a "$dir" "$out/"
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
    fi

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix WEBKIT_GST_ALLOWED_URI_PROTOCOLS : "asset"
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "${
        lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gstPlugins
      }"
      # NVIDIA + WebKit explicit sync. https://github.com/tauri-apps/tauri/issues/9394
      --set-default __NV_DISABLE_EXPLICIT_SYNC 1
    )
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
    license =
      if license == "mit" then
        lib.licenses.mit
      else
        [
          lib.licenses.mit
          lib.licenses.asl20
        ];
  };
}
