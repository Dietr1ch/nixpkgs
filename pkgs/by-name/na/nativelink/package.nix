{
  lib,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  cacert,
  pkg-config,
  zstd,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nativelink";
  version = "1.10.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TraceMachina";
    repo = "nativelink";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SmgvGJR7oSLNdyBwKPFdnYfkO0YWJKHHYsXBy6CHJT4=";
  };

  cargoHash = "sha256-tBJ5Pp7K58oZUGgFCWqY7D1aErVMulYbiOgO64TTqOg=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    zstd
  ];

  env = {
    AWS_LC_SYS_USE_SYSTEM = true;
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  # NOTE: The workspace crates have integration tests that download MongoDB and
  # require cloud credentials, so only test the root package here.
  cargoTestFlags = [ "--lib" ];
  nativeCheckInputs = [ cacert ];
  preCheck = ''
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
  '';

  __darwinAllowLocalNetworking = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "High-performance build cache and remote execution system";
    homepage = "https://github.com/TraceMachina/nativelink";
    changelog = "https://github.com/TraceMachina/nativelink/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.fsl11Asl20;
    maintainers = with lib.maintainers; [ Dietr1ch ];
    mainProgram = "nativelink";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
