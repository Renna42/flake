{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "discscape";
  version = "0-unstable-2026-11-28";

  src = fetchFromGitHub {
    owner = "Isoheptane";
    repo = "discscape";
    rev = "80f08a3be5c67a84c2548e350cdb825bb6b8174d";
    hash = "sha256-6o0lawti4+OXKV+4mBSLWhPqmS8OyJ7TVw+bydqdWrs=";
  };

  cargoHash = "sha256-6rv2MylJLaj9Dk+lLQ6oYAG0qoRtZUcglaMcijIFr8k=";

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--flake"
      "--version=branch"
    ];
  };

  meta = {
    description = "Paint visible image on optical discs (CD)";
    homepage = "https://github.com/Isoheptane/discscape";
    license = lib.licenses.mit;
    mainProgram = "discscape";
    maintainers = with lib.maintainers; [
      Renna42
    ];
    platforms = lib.platforms.unix;
  };
})
