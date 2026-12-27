{
  lib,
  fetchFromGitHub,
  rustPlatform,
  orender,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "harletty-bridge";
  version = "0.10.0";

  outputs = [
    "out"
    "lib"
  ];

  src = fetchFromGitHub {
    name = finalAttrs.pname;
    owner = "harletty";
    repo = "harletty-bridge";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rVzhHAJKBvT4PoF8kDm4ka/XIMZGIXshL4rDOQ1Q3Fk=";
  };

  sourceRoot = finalAttrs.pname;

  postUnpack = ''
    ln -s "${orender.src}" Omniphony
  '';

  cargoHash = "sha256-l5nubW6uZsAU93+2gwWa/95mq3+rSqNr0jlrdvNb9bM=";

  env.VERGEN_GIT_DESCRIBE = finalAttrs.version;
  auditable = false;

  postInstall = ''
    if [ -d "$out/lib" ]; then
      mkdir -p "$lib"
      mv "$out/lib" "$lib/"
    fi
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v([0-9]+\\.[0-9]+\\.[0-9]+)$"
    ];
  };

  meta = {
    description = "Dolby TrueHD / E-AC-3 (Atmos) decoder bridge plugin for the Omniphony renderer";
    homepage = "https://github.com/harletty/harletty-bridge";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      Renna42
    ];
    mainProgram = "harletty";
    platforms = lib.platforms.unix;
  };
})
