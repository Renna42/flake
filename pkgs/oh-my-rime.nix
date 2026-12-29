{
  sources,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  inherit (sources.oh-my-rime) pname version src;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/rime-data
    cp -r *.yaml *.lua dicts lua opencc $out/share/rime-data/

    runHook postInstall
  '';
}
