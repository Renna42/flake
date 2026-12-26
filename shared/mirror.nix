{
  config,
  lib,
  ...
}: let
  release = lib.trivial.release;

  channelsBase = "https://mirrors.mirrorz.org/nix-channels";
  channelsStore = "${channelsBase}/store";

  pipUrl = "https://mirrors.mirrorz.org/pypi/web/simple";
  rustupUrl = "https://mirrors.mirrorz.org/rustup";
  cargoUrl = "sparse+https://mirrors.mirrorz.org/crates.io-index/";
  goproxyValue = "https://goproxy.cn,direct";
  npmUrl = "https://registry.npmmirror.com";

  mkNixpkgsRegistry = name: {
    from = {
      id = "nixpkgs";
      type = "indirect";
      ref = name;
    };
    to = {
      type = "tarball";
      url = "${channelsBase}/${name}/nixexprs.tar.zst";
    };
    exact = true;
  };
in {
  options = {
    renna.enableMirrorSubstituter = lib.mkEnableOption "domestic mirrors for Nix and developer toolchains";
  };

  config = lib.mkIf config.renna.enableMirrorSubstituter {
    nix = {
      settings.substituters = lib.mkBefore [channelsStore];
      registry =
        lib.genAttrs [
          "nixpkgs-unstable"
          "nixos-unstable"
          "nixos-unstable-small"
          "nixos-${release}"
          "nixos-${release}-small"
          "nixpkgs-${release}"
        ]
        mkNixpkgsRegistry;
    };

    environment = {
      variables = {
        # Python
        PIP_INDEX_URL = pipUrl;
        UV_DEFAULT_INDEX = pipUrl;

        # Rust
        RUSTUP_DIST_SERVER = rustupUrl;
        RUSTUP_UPDATE_ROOT = "${rustupUrl}/rustup";
        CARGO_REGISTRIES_CRATES_IO_PROTOCOL = "sparse";
        CARGO_REGISTRIES_CRATES_IO_INDEX = cargoUrl;

        # Go
        GOPROXY = goproxyValue;

        # Node.js
        NPM_CONFIG_REGISTRY = npmUrl;
        YARN_NPM_REGISTRY_SERVER = npmUrl;
        NODEJS_ORG_MIRROR = "https://npmmirror.com/mirrors/node";
        ELECTRON_MIRROR = "https://npmmirror.com/mirrors/electron/";

        # Flutter
        PUB_HOSTED_URL = "https://pub.flutter-io.cn";
        FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn";
      };

      etc = {
        "pip.conf".text = ''
          [global]
          index-url = ${pipUrl}
        '';

        "npmrc".text = ''
          registry=${npmUrl}
        '';
      };
    };
  };
}
