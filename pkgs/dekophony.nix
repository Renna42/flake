{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "dekophony";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "TheM14";
    repo = "Dekophony";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OGyGUfaXRtO4+MeIj3sBX6107j0pF9TK4XLb3nFQkK8=";
  };

  nativeBuildInputs = [
    cmake
  ];

  hardeningDisable = [
    "libcxxhardeningfast"
  ];

  meta = {
    description = "An open-source, modular framework for object-based audio processing";
    homepage = "https://github.com/TheM14/Dekophony";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
