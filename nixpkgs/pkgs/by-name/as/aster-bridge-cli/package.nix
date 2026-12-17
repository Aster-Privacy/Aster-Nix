{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  dbus,
  openssl,
  sqlcipher,
  versionCheckHook,
  nixosTests,
}:

let
  version = "1.0.22";

  bridge-src = fetchFromGitHub {
    owner = "Aster-Privacy";
    repo = "Aster-Bridge";
    tag = "v${version}";
    hash = "sha256-F1c4kMFaZH1QnnyYKZTcmNJsw2CJlMZNoFwYJjsx07E=";
  };

  mail-src = fetchFromGitHub {
    owner = "Aster-Privacy";
    repo = "Aster-Mail";
    rev = "091928c50b36c22fb7f40a1250e39a1c3c9b752e";
    sparseCheckout = [ "aster-crypto" ];
    hash = "sha256-2fuoVXdIqC8slj5drHF2P8oGNoP5mkayBYtJTMP2ejk=";
  };
in
rustPlatform.buildRustPackage {
  pname = "aster-bridge-cli";
  inherit version;

  src = bridge-src;
  sourceRoot = "source/src-tauri";

  postUnpack = ''
    cp -r ${mail-src} Aster-Mail
    chmod -R u+w Aster-Mail
  '';

  cargoHash = "sha256-YLPO4t2r52HGZvtq597qjCNo/nkpEK5Iq3XusihkCCo=";

  cargoBuildFlags = [
    "--package"
    "aster-bridge-cli"
  ];
  checkType = "debug";
  cargoTestFlags = [
    "--package"
    "aster-bridge-cli"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    dbus
    openssl
    sqlcipher
  ];

  env.LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/aster-bridge";

  passthru = {
    inherit mail-src;
    updateScript = ./update.sh;
    tests.nixos = nixosTests.aster-bridge;
  };

  meta = {
    description = "Headless Aster Bridge: local IMAP, SMTP, JMAP, POP3, and CardDAV for Aster Mail";
    homepage = "https://astermail.org";
    changelog = "https://github.com/Aster-Privacy/Aster-Bridge/releases/tag/v${version}";
    license = lib.licenses.agpl3Plus;
    mainProgram = "aster-bridge";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ findleyl ];
  };
}
