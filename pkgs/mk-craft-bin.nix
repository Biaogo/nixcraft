# Shared builder for prebuilt *Craft Linux release tarballs.
# Upstream releases ship a clean FHS-style tree (bin/, optional lib/, share/)
# built against glibc >= 2.35, including GUI + CLI binaries, .desktop entries,
# hicolor icons, MIME definitions, metainfo, man pages, and shell completions.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  autoAddDriverRunpath,
  makeBinaryWrapper,
  wayland,
  libxkbcommon,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  vulkan-loader,
  libglvnd,
  dbus,
  alsa-lib,
  fontconfig,
  openssl,
  zstd,
  zlib,
}:

{
  pname,
  repo,
  version,
  description,
  homepage ? "https://github.com/${repo}",
  license ? "mit-asl20",
  mainProgram ? pname,
  url,
  hash,
  platforms ? [ stdenv.hostPlatform.system ],
}:

let
  runtimeLibs = [
    libxkbcommon
    wayland
    libx11
    libxcb
    libxcursor
    libxi
    libxrandr
    vulkan-loader
    libglvnd
    dbus
    alsa-lib
    fontconfig
  ];
  licenseMap = {
    mit = lib.licenses.mit;
    mit-asl20 = with lib.licenses; [
      mit
      asl20
    ];
    asl20 = lib.licenses.asl20;
    gpl3Plus = lib.licenses.gpl3Plus;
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

  # autoPatchelfHook runs first to resolve DT_NEEDED and append runtimeLibs to
  # RUNPATH; autoAddDriverRunpath then prepends /run/opengl-driver/lib.
  nativeBuildInputs = [
    autoPatchelfHook
    autoAddDriverRunpath
    makeBinaryWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    openssl
    zstd
    zlib
  ]
  ++ runtimeLibs;

  # Libraries loaded via dlopen (winit, wgpu, audio, dbus, fontconfig) live in
  # ELF RUNPATH instead of LD_LIBRARY_PATH so child processes are not polluted.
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
      for b in "$out"/bin/*; do
        [ -f "$b" ] && [ -x "$b" ] || continue
        wrapProgram "$b" \
          --prefix PATH : "${lib.makeBinPath [ fontconfig ]}"
      done
    fi

    if [ -d "$out/share/applications" ]; then
      for f in "$out"/share/applications/*.desktop; do
        [ -f "$f" ] || continue
        substituteInPlace "$f" --replace-quiet "Exec=/usr/bin/" "Exec="
      done
    fi

    runHook postInstall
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
    license = licenseMap.${license} or licenseMap.mit-asl20;
  };
}
