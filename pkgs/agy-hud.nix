{
  lib,
  stdenvNoCC,
  fetchurl,
  bun,
  makeWrapper,
  nix-update-script,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "agy-hud";
  version = "0.1.25";

  src = fetchurl {
    url = "https://github.com/franksde/agy-hud/releases/download/v${finalAttrs.version}/agy-hud.tar.gz";
    hash = "sha256-jjG3zRZywMqAtqqpy7jsk8lW+3DIKLkXffKW9N6j1bg=";
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/agy-hud/dist $out/bin
    cp bunfig.toml $out/share/agy-hud/
    cp dist/agy-hud.js $out/share/agy-hud/dist/

    makeWrapper ${lib.getExe bun} $out/bin/agy-hud \
      --add-flags "--config=$out/share/agy-hud/bunfig.toml" \
      --add-flags "$out/share/agy-hud/dist/agy-hud.js"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Antigravity CLI status-line HUD plugin";
    homepage = "https://github.com/franksde/agy-hud";
    changelog = "https://github.com/franksde/agy-hud/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "agy-hud";
    platforms = bun.meta.platforms;
  };
})
