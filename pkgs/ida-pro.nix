{
  lib,
  stdenv,
  ida-free ? null,
  requireFile,
  python313,
  libxtst ? null,
  hexPatches ? [],
}: let
  pythonForIDA = python313.withPackages (ps: with ps; [rpyc]);
in
  if stdenv.hostPlatform.isDarwin
  then
    pythonForIDA.overrideAttrs (old: {
      passthru =
        (old.passthru or {})
        // {
          python = pythonForIDA;
        };
    })
  else
    (ida-free.override {
      inherit hexPatches;
    }).overrideAttrs (new: old: {
      pname = "ida-pro";
      version = "9.5.261026";

      src = requireFile {
        name = "ida-pro_95_x64linux.run";
        url = "https://my.hex-rays.com/";
        sha256 = "f8bbc7904ab7ab1b864bbaa698374396d52afacd3c39403db6dff2d0cf355075";
      };

      buildInputs =
        (old.buildInputs or [])
        ++ [
          libxtst
          pythonForIDA
        ];

      postInstall =
        (old.postInstall or "")
        + ''
          IDADIR="$out/opt/$pname-$version"
          mkdir -p "$out/bin"

          for bin in ida idat; do
            if [ -f "$IDADIR/$bin" ]; then
              wrapProgram "$IDADIR/$bin" \
                --set IDADIR "$IDADIR" \
                --set QT_PLUGIN_PATH "$IDADIR/plugins" \
                --unset QT_QPA_PLATFORMTHEME \
                --prefix PYTHONPATH : "${pythonForIDA}/${pythonForIDA.sitePackages}" \
                --prefix PATH : "${pythonForIDA}/bin:$IDADIR" \
                --prefix LD_LIBRARY_PATH : "$IDADIR:${pythonForIDA}/lib"
              ln -sf "$IDADIR/$bin" "$out/bin/$bin"
            fi
          done

          if [ -f "$IDADIR/idapyswitch" ]; then
            ln -sf "$IDADIR/idapyswitch" "$out/bin/idapyswitch"
          fi
        '';

      passthru =
        (old.passthru or {})
        // {
          python = pythonForIDA;
        };

      meta =
        (old.meta or {})
        // {
          description = "The world's smartest and most feature-full disassembler";
          homepage = "https://hex-rays.com/ida-pro/";
          changelog = "https://hex-rays.com/products/ida/news/";
          license = lib.licenses.unfree;
          mainProgram = "ida";
          platforms = ["x86_64-linux"];
          sourceProvenance = with lib.sourceTypes; [
            binaryNativeCode
          ];
        };
    })
