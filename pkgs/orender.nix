{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  validatePkgConfig,
  pkg-config,
  pipewire,
}: let
  inherit (stdenv) hostPlatform;
in
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "orender";
    version = "0.8.0";

    outputs = [
      "out"
      "lib"
      "dev"
    ];

    src = fetchFromGitHub {
      owner = "mgth";
      repo = "Omniphony";
      tag = "v${finalAttrs.version}";
      hash = "sha256-wVFArzFkhOXa2cAeHZEDcF6svayIaPaRpDOgSRVi7Os=";
    };

    cargoRoot = "omniphony-renderer";
    buildAndTestSubdir = "omniphony-renderer";

    cargoHash = "sha256-bnJEZSqRQf9KfyuiDaVl7HIK/RlNX9WAXFCn8BjfYoU=";

    cargoBuildFlags = [
      "-p"
      "omniphony-renderer"
      "-p"
      "orender_ffi"
    ];

    nativeBuildInputs = [
      pkg-config
      rustPlatform.bindgenHook
      validatePkgConfig
    ];

    buildInputs = lib.optionals hostPlatform.isLinux [
      pipewire
    ];

    preBuild = ''
      unset AWS_LC_SYS_USE_SYSTEM
    '';

    postPatch = ''
      grep -rl '/usr/share/orender/layouts' omniphony-renderer | while read -r f; do
        substituteInPlace "$f" --replace-fail '/usr/share/orender/layouts' "$out/share/orender/layouts"
      done
    '';

    postInstall = ''
      mkdir -p "$lib/lib"
      ${lib.optionalString hostPlatform.isLinux ''
        soname="$(patchelf --print-soname "$out/lib/liborender.so")"
        mv "$out/lib/liborender.so" "$lib/lib/liborender.so.${finalAttrs.version}"
        ln -s "liborender.so.${finalAttrs.version}" "$lib/lib/$soname"
        ln -s "$soname" "$lib/lib/liborender.so"
      ''}
      ${lib.optionalString hostPlatform.isDarwin ''
        mv "$out/lib/liborender"* "$lib/lib/"
      ''}
      rmdir "$out/lib"

      install -Dm644 omniphony-renderer/orender_ffi/include/orender.h -t "$dev/include"
      install -Dm644 omniphony-renderer/orender_ffi/orender.pc.in "$dev/lib/pkgconfig/orender.pc"
      substituteInPlace "$dev/lib/pkgconfig/orender.pc" \
        --replace-fail "@PREFIX@" "$out" \
        --replace-fail "@VERSION@" "${finalAttrs.version}"
      sed -i -E \
        -e "s|^libdir=.*|libdir=$lib/lib|" \
        -e "s|^includedir=.*|includedir=$dev/include|" \
        "$dev/lib/pkgconfig/orender.pc"

      install -Dm644 layouts/*.yaml -t "$out/share/orender/layouts"
      install -Dm644 layouts/legacy/*.yaml -t "$out/share/orender/layouts/legacy"

      ${lib.optionalString hostPlatform.isLinux ''
        install -Dm644 packaging/systemd/omniphony-renderer.service -t "$out/lib/systemd/user"
        substituteInPlace "$out/lib/systemd/user/omniphony-renderer.service" \
          --replace-warn "/usr/bin/orender" "$out/bin/orender"
      ''}
    '';

    doCheck = false;

    meta = {
      description = "Bridge-driven spatial audio decoding and rendering";
      homepage = "https://github.com/mgth/Omniphony";
      license = lib.licenses.gpl3Plus;
      maintainers = with lib.maintainers; [
        Renna42
      ];
      mainProgram = "orender";
    };
  })
