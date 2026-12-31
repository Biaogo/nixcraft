# Shared builder for prebuilt Linux .AppImage desktop apps.
# Upstream ships a type-2 AppImage (squashfs runtime + payload tree):
#   usr/bin/*, usr/lib/* (bundled gtk/webkit/gstreamer), usr/share/{applications,icons}
# The AppImage is extracted and run inside an FHS env via appimageTools.wrapType2,
# so the upstream AppRun (LD_LIBRARY_PATH, GStreamer/GTK hooks) keeps working.
{
  lib,
  fetchurl,
  appimageTools,
}:

{
  pname,
  repo,
  version,
  description,
  homepage ? "https://github.com/${repo}",
  license ? "mit",
  mainProgram ? pname,
  url,
  hash,
  platforms ? [ "x86_64-linux" ],
}:

let
  licenseMap = {
    mit = lib.licenses.mit;
    mit-asl20 = with lib.licenses; [
      mit
      asl20
    ];
    asl20 = lib.licenses.asl20;
    gpl3 = lib.licenses.gpl3Only;
    gpl3Plus = lib.licenses.gpl3Plus;
  };
in
appimageTools.wrapType2 (finalAttrs: {
  inherit pname version;

  src = fetchurl {
    inherit url hash;
  };

  # The FHS env exposes exactly one bin/<executableName> entry point; use the
  # upstream launcher name so the shipped .desktop's Exec= keeps resolving.
  executableName = mainProgram;

  extraPkgs =
    pkgs: with pkgs; [
      gtk3
      gdk-pixbuf
      glib
      glib-networking
      libsoup_3
      webkitgtk_4_1
      alsa-lib
      dbus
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

  extraInstallCommands = ''
    if [ -d "${finalAttrs.contents}/usr/share/icons" ]; then
      mkdir -p "$out/share"
      cp -a "${finalAttrs.contents}/usr/share/icons" "$out/share/"
    fi

    # A single shipped .desktop is installed under <mainProgram>.desktop so the
    # FHS wrapper entry point and the desktop entry agree on the name.
    for f in "${finalAttrs.contents}"/usr/share/applications/*.desktop; do
      [ -f "$f" ] || continue
      install -Dm444 "$f" "$out/share/applications/${mainProgram}.desktop"
    done
  '';

  meta = {
    inherit
      description
      homepage
      platforms
      ;
    inherit mainProgram;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = licenseMap.${license} or licenseMap.mit;
  };
})
