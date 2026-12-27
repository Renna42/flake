{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "dekophony";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "TheM14";
    repo = "Dekophony";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UsACSot/T5c5RY3jb0PXLt7zHoeiZEa6lpJmo5nR3AE=";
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
