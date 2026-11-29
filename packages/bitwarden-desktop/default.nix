{
  appimageTools,
  fetchurl,
  lib,
  patchelf,
  stdenv,
  ...
}:
let
  pname = "bitwarden-desktop";
  version = "2026.11.0";
  # Official OSS release, including its matching Electron 43.8.6 runtime.
  # Keep this scoped to Bitwarden instead of updating the desktop's Qt graph.
  src = fetchurl {
    url = "https://github.com/bitwarden/clients/releases/download/desktop-v${version}/oss-Bitwarden-${version}-x86_64.AppImage";
    hash = "sha256-o6JqCNdFdzENSZxzkCbr+2CGRXDVvhjRrs30P0EnutI=";
  };
  contents = appimageTools.extractType2 {
    inherit pname version src;
    # Use the supplied platform-selection wrapper directly. AppRun otherwise
    # silently adds --no-sandbox and contains desktop integration/update logic.
    postExtract = ''
      rm "$out/AppRun"
      ln -s bitwarden "$out/AppRun"
      # Browsers invoke the native-messaging proxy outside the FHS wrapper.
      # Give it NixOS's loader/libraries while preserving upstream's discovery
      # beside bitwarden-app. The application's other binaries run inside FHS.
      ${patchelf}/bin/patchelf \
        --set-interpreter ${stdenv.cc.bintools.dynamicLinker} \
        --set-rpath ${
          lib.makeLibraryPath [
            stdenv.cc.cc.lib
            stdenv.cc.libc
          ]
        } \
        "$out/desktop_proxy"
    '';
  };
in
appimageTools.wrapAppImage {
  inherit pname version;
  src = contents;
  # /etc/nixos-config is not mounted inside an FHS environment. Launching from
  # that repository must work just as it does from the desktop menu.
  extraBwrapArgs = [
    "--chdir"
    "/tmp"
  ];
  extraInstallCommands = ''
    install -Dm644 ${contents}/bitwarden.desktop $out/share/applications/bitwarden.desktop
    substituteInPlace $out/share/applications/bitwarden.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox' 'Exec=bitwarden-desktop'
    cp -r ${contents}/usr/share/icons $out/share/
    ln -s $out/bin/bitwarden-desktop $out/bin/bitwarden
  '';
  meta = {
    description = "Bitwarden desktop vault, official OSS build";
    homepage = "https://bitwarden.com";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "bitwarden-desktop";
  };
}
