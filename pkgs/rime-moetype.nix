{
  stdenvNoCC,
  sources,
}:
stdenvNoCC.mkDerivation {
  inherit (sources.rime-moetype) pname version src;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/rime-data/dicts
    cp $src $out/share/rime-data/dicts/moe.dict.yaml

    runHook postInstall
  '';
}
