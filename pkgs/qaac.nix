{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  apple-sdk_15,
  flac,
  libopus,
  libvorbis,
  libsndfile,
  soxr,
  wavpack,
  makeWrapper,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "qaac";
  version = "3.07";

  src = fetchFromGitHub {
    owner = "nu774";
    repo = "qaac";
    rev = "v${finalAttrs.version}";
    hash = "sha256-sdvzULWvX3IV65MbgmGogHhqx2xhqtTKsAk4+rGLLNM=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    makeWrapper
  ];

  buildInputs = [
    apple-sdk_15
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 qaac $out/bin/qaac
    install -Dm755 refalac $out/bin/refalac
    runHook postInstall
  '';

  postFixup = let
    codecLibPath = lib.makeLibraryPath [
      flac
      libopus
      libsndfile
      libvorbis
      soxr
      wavpack
    ];
  in ''
    wrapProgram $out/bin/qaac \
      --prefix DYLD_LIBRARY_PATH : "${codecLibPath}"
    wrapProgram $out/bin/refalac \
      --prefix DYLD_LIBRARY_PATH : "${codecLibPath}"
  '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/refalac --check
    $out/bin/qaac --check
    $out/bin/qaac --formats

    head -c 176400 /dev/zero > "$TMPDIR/smoke.raw"
    $out/bin/refalac --raw -o "$TMPDIR/smoke_alac.m4a" "$TMPDIR/smoke.raw"
    $out/bin/qaac --raw -o "$TMPDIR/smoke_aac.m4a" "$TMPDIR/smoke.raw"

    runHook postInstallCheck
  '';

  meta = {
    description = "CLI QuickTime AAC/ALAC encoder";
    homepage = "https://github.com/nu774/qaac";
    license = with lib.licenses; [
      publicDomain # qaac
      asl20 # ALAC
      mpl11 # TagLib, uchardet
      bsd3 # Ogg, Vorbis, FLAC, Opus, FreeBSD getopt
      mit # libsoundio
      bsl10 # utfcpp
      unfreeRedistributable # mmtisobmff (Fraunhofer FDK MPEG-H)
    ];
    mainProgram = "qaac";
    platforms = lib.platforms.darwin;
  };
})
