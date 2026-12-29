{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm,
  nodejs-slim,
  nix-update-script,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "obsidian-mcp-server";
  version = "1.1.12";

  src = fetchFromGitHub {
    owner = "Leonezz";
    repo = "obsidian-mcp-server";
    tag = finalAttrs.version;
    hash = "sha256-KVhNY/MQo3lhDp8CKlAwbWt27feIuq6ng/QfOzeiJu8=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 4;
    hash = "sha256-tA08F4xadzURR7Ro5YlSP4zhXC8/CHGy6eDd+Vf3/z8=";
  };

  nativeBuildInputs = [
    nodejs-slim
    pnpmConfigHook
    pnpm
  ];

  buildPhase = ''
    runHook preBuild

    pnpm run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp main.js manifest.json styles.css $out/

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Expose your Obsidian vault to AI agents via Model Context Protocol (MCP)";
    homepage = "https://github.com/Leonezz/obsidian-mcp-server";
    changelog = "https://github.com/Leonezz/obsidian-mcp-server/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      Renna42
    ];
    platforms = lib.platforms.all;
  };
})
