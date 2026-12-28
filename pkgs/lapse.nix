{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  ffmpeg,
  fftw,
  libfvad,
  zlib,
  onnxruntime,
  python3Packages,
  makeWrapper,
  ctestCheckHook,
  withSilero ? false,
}: let
  onnxLib = "${lib.getLib onnxruntime}/lib/libonnxruntime${stdenv.hostPlatform.extensions.sharedLibrary}";
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "lapse" + lib.optionalString withSilero "-silero";
    version = "2.6.1";

    src = fetchFromGitHub {
      owner = "Schwponaco-org";
      repo = "lapse";
      rev = "v${finalAttrs.version}";
      hash = "sha256-Pqvu/KwQtgE6TzJ3RyvpXwlAzkutfrXkX+5dcew/Ffs=";
    };

    nativeBuildInputs =
      [
        cmake
        pkg-config
      ]
      ++ lib.optional withSilero makeWrapper;

    buildInputs = [
      ffmpeg
      fftw
      libfvad
      zlib
    ];

    doCheck = true;

    postPatch = ''
      substituteInPlace engine/decoder.h \
        --replace-fail '#include <fvad.h>' $'extern "C" {\n#include <fvad.h>\n}'
    '';

    postInstall = lib.optionalString withSilero ''
      install -Dm644 "${python3Packages.silero-vad.src}/src/silero_vad/data/silero_vad.onnx" \
        "$out/share/lapse/silero_vad.onnx"

      wrapProgram "$out/bin/lapse" \
        --set-default LAPSE_ONNXRUNTIME "${onnxLib}" \
        --set-default LAPSE_VAD_MODEL "$out/share/lapse/silero_vad.onnx"
    '';

    nativeCheckInputs = [
      ctestCheckHook
    ];

    meta = {
      description = "Language-Agnostic Playback Synchronization Engine";
      homepage = "https://github.com/Schwponaco-org/lapse";
      license = lib.licenses.gpl3Plus;
      mainProgram = "lapse";
      platforms = lib.platforms.unix;
    };
  })
