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
  version = "1.0.26";

  bridge-src = fetchFromGitHub {
    owner = "Aster-Privacy";
    repo = "Aster-Bridge";
    tag = "v${version}";
    hash = "sha256-a1ofPCmNgf1SlC86D6xTioAENkNJUb9kIcfBUmgok5I=";
  };

  mail-src = fetchFromGitHub {
    owner = "Aster-Privacy";
    repo = "Aster-Mail";
    rev = "36edf60f9e92562e89e3e60cdb99fc74e38f71d9";
    sparseCheckout = [ "aster-crypto" ];
    hash = "sha256-K1bIqJjK2igtthyf7a3bVKVxJyNgnPorFWwiAQ4qlrk=";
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

  cargoHash = "sha256-c5WQyNh/aCPKULl184rYL5mM4ZM9vXwpZe7iizPx+s8=";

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
