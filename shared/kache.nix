{
  options,
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.renna.kache;
  isNixOS = options ? systemd;
  isDarwin = options ? launchd;
in {
  options.renna.kache = {
    enable = lib.mkEnableOption "Kache, a zero-copy content-addressed compiler cache for Rust, C/C++, and CUDA";

    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      defaultText = lib.literalExpression "pkgs.kache";
      description = "Kache package to use (defaults to prev.kache inside the overlay to avoid recursion).";
    };

    cacheDir = lib.mkOption {
      type = lib.types.str;
      default =
        if isDarwin
        then "/private/var/cache/kache"
        else "/var/cache/kache";
      description = "Directory where Kache stores its local content-addressed cache.";
    };

    cacheSize = lib.mkOption {
      type = lib.types.str;
      default = "15GiB";
      description = "Maximum local disk cache size (KACHE_MAX_SIZE / local_max_size).";
    };

    packageNames = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Attribute paths (top-level or dot-separated nested) to build with Kache.";
    };

    trace = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Trace Kache usage during evaluation.";
    };

    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra shell commands injected into Kache compiler wrappers.";
    };
  };
  config = lib.mkMerge [
    {
      warnings = lib.optional (builtins.elem "kache" cfg.packageNames) ''
        renna.kache.packageNames contains "kache", which has been ignored to prevent infinite recursion.
      '';

      nixpkgs.overlays =
        [
          (final: prev: let
            kachePkg =
              if cfg.package != null
              then cfg.package
              else prev.kache;
            kacheBin = lib.getExe kachePkg;

            kacheConfigFile = final.writeText "kache-config.toml" ''
              [cache]
              local_max_size = "${cfg.cacheSize}"
            '';

            dirCheckScript = ''
              if [ ! -d "$KACHE_CACHE_DIR" ]; then
                echo "=====" >&2
                echo "Directory '$KACHE_CACHE_DIR' does not exist" >&2
                echo "Please create it with:" >&2
                echo "  sudo mkdir -p -m1777 '$KACHE_CACHE_DIR'" >&2
                echo "and ensure '$KACHE_CACHE_DIR' is in nix.settings.extra-sandbox-paths" >&2
                echo "=====" >&2
                exit 1
              fi
              if [ ! -w "$KACHE_CACHE_DIR" ]; then
                echo "=====" >&2
                echo "Directory '$KACHE_CACHE_DIR' is not writable for user $(whoami)" >&2
                echo "Please verify its permissions with:" >&2
                echo "  sudo chmod 1777 '$KACHE_CACHE_DIR'" >&2
                echo "=====" >&2
                exit 1
              fi
            '';

            kacheRustcWrapper = final.writeShellScript "kache-rustc-wrapper" ''
              set -e
              umask 000
              export KACHE_CACHE_DIR="${cfg.cacheDir}"
              export KACHE_MAX_SIZE="${cfg.cacheSize}"
              export KACHE_HOST_CONFIG="${kacheConfigFile}"
              export KACHE_RUNTIME_DIR="''${KACHE_RUNTIME_DIR:-''${TMPDIR:-/tmp}/kache-run}"
              mkdir -p -m 0700 "$KACHE_RUNTIME_DIR"
              ${cfg.extraConfig}
              ${dirCheckScript}
              exec ${kacheBin} "$@"
            '';
          in {
            kacheLinks = lib.makeOverridable (
              {
                unwrappedCC,
                extraConfig ? cfg.extraConfig,
              }: let
                # 无论传入的是裸编译器还是多层 cc-wrapper，都剥到最底层
                realCC =
                  if (unwrappedCC ? cc) && (unwrappedCC.cc != unwrappedCC)
                  then unwrappedCC.cc
                  else unwrappedCC;

                kacheExec = final.writeShellScript "kache-cc-exec" ''
                  set -e
                  umask 000
                  export KACHE_CACHE_DIR="${cfg.cacheDir}"
                  export KACHE_MAX_SIZE="${cfg.cacheSize}"
                  export KACHE_HOST_CONFIG="${kacheConfigFile}"
                  export KACHE_RUNTIME_DIR="''${KACHE_RUNTIME_DIR:-''${TMPDIR:-/tmp}/kache-run}"
                  mkdir -p -m 0700 "$KACHE_RUNTIME_DIR"
                  ${extraConfig}
                  ${dirCheckScript}
                  exec ${kacheBin} "$@"
                '';
              in
                final.runCommand "kache-links-${realCC.name or "cc"}" {
                  passthru =
                    (realCC.passthru or {})
                    // {
                      isClang = realCC.isClang or false;
                      isGNU = realCC.isGNU or false;
                      isKache = true;
                      version = realCC.version or "";
                      lib = realCC.lib or realCC;
                    };
                  meta = realCC.meta or {};
                } ''
                  mkdir -p "$out/bin"
                  for d in ${realCC}/*; do
                    base="$(basename "$d")"
                    if [ "$base" != "bin" ] && [ "$base" != "nix-support" ]; then
                      ln -s "$d" "$out/$base"
                    fi
                  done

                  for bin in ${realCC}/bin/*; do
                    name="$(basename "$bin")"
                    case "$name" in
                      gcc|g++|cc|c++|clang|clang++|nvcc|*-gcc|*-g++|*-cc|*-c++|*-clang|*-clang++|gcc-[0-9]*|g++-[0-9]*|clang-[0-9]*|clang++-[0-9]*)
                        printf '#!%s\nexec %s "%s" "$@"\n' "${final.runtimeShell}" "${kacheExec}" "$bin" > "$out/bin/$name"
                        chmod +x "$out/bin/$name"
                        ;;
                      *)
                        ln -s "$bin" "$out/bin/$name"
                        ;;
                    esac
                  done
                ''
            );

            kacheWrapper = lib.makeOverridable (
              {
                cc ? prev.stdenv.cc,
                extraConfig ? cfg.extraConfig,
              }:
                if (cc.isKache or false)
                then cc
                else let
                  realCC = cc.cc or cc;
                  links = final.kacheLinks {
                    unwrappedCC = realCC;
                    inherit extraConfig;
                  };
                in
                  cc.overrideAttrs (old: {
                    name = "kache-${old.name or "cc-wrapper"}";
                    passthru = (old.passthru or {}) // {isKache = true;};
                    postFixup = ''
                      ${old.postFixup or ""}
                      for bin in "$out"/bin/*; do
                        if [ -f "$bin" ] && [ ! -L "$bin" ] && grep -qF "${realCC}/bin/" "$bin"; then
                          substituteInPlace "$bin" --replace-quiet "${realCC}/bin/" "${links}/bin/"
                        fi
                      done
                    '';
                  })
            ) {};

            mkKacheStdenv = baseStdenv:
              final.overrideCC baseStdenv (final.kacheWrapper.override {
                inherit (baseStdenv) cc;
              });

            kacheStdenv = final.mkKacheStdenv prev.stdenv;
            kacheClangStdenv = final.mkKacheStdenv prev.clangStdenv;

            kacheHook =
              final.makeSetupHook {
                name = "kache-hook";
                propagatedBuildInputs = [kachePkg];
              } (final.writeText "kache-hook.sh" ''
                export KACHE_CACHE_DIR="${cfg.cacheDir}"
                export KACHE_MAX_SIZE="${cfg.cacheSize}"
                export KACHE_HOST_CONFIG="${kacheConfigFile}"
                export RUSTC_WRAPPER="${kacheRustcWrapper}"
                export CC_KNOWN_WRAPPER_CUSTOM="kache"

                _kacheSetupCompilers() {
                  export KACHE_RUNTIME_DIR="''${TMPDIR:-/tmp}/kache-run"
                  mkdir -p -m 0700 "$KACHE_RUNTIME_DIR"

                  if [ -z "''${NIX_KACHE_CC_WRAPPED:-}" ]; then
                    export CMAKE_C_COMPILER_LAUNCHER="${kacheRustcWrapper}"
                    export CMAKE_CXX_COMPILER_LAUNCHER="${kacheRustcWrapper}"
                    case "''${CC:-}" in
                      *"kache"*) ;;
                      *) export CC="${kacheRustcWrapper} ''${CC:-cc}" ;;
                    esac
                    case "''${CXX:-}" in
                      *"kache"*) ;;
                      *) export CXX="${kacheRustcWrapper} ''${CXX:-c++}" ;;
                    esac
                  fi
                }

                _kacheCheckDir() {
                  ${dirCheckScript}
                }

                preConfigureHooks+=(_kacheSetupCompilers)
                preBuildHooks+=(_kacheCheckDir)
              '');

            withKache = name: pkg: let
              fnArgs =
                if pkg ? override
                then lib.functionArgs pkg.override
                else {};
              wrapped =
                if fnArgs ? stdenv
                then
                  (pkg.override {
                    stdenv =
                      if (pkg.stdenv.cc.isClang or false)
                      then final.kacheClangStdenv
                      else final.kacheStdenv;
                  }).overrideAttrs (old: {
                    env =
                      (old.env or {})
                      // {
                        RUSTC_WRAPPER = "${kacheRustcWrapper}";
                        CC_KNOWN_WRAPPER_CUSTOM = "kache";
                      };
                  })
                else
                  pkg.overrideAttrs (old: {
                    nativeBuildInputs = (old.nativeBuildInputs or []) ++ [final.kacheHook];
                  });
            in
              if cfg.trace
              then builtins.trace "with kache: ${name}" wrapped
              else wrapped;
          })
        ]
        ++ lib.optionals (cfg.enable && cfg.packageNames != []) [
          (final: prev: let
            safePackageNames = builtins.filter (p: p != "kache") cfg.packageNames;
            updates =
              map (pathStr: {
                path = lib.splitString "." pathStr;
                update = orig: final.withKache pathStr orig;
              })
              safePackageNames;

            topKeys = lib.unique (map (u: builtins.head u.path) updates);
          in
            lib.genAttrs topKeys (
              topKey: let
                relevant = builtins.filter (u: builtins.head u.path == topKey) updates;
                subUpdates =
                  map (u: {
                    path = builtins.tail u.path;
                    inherit (u) update;
                  })
                  relevant;
              in
                if builtins.any (u: u.path == []) subUpdates
                then final.withKache topKey prev.${topKey}
                else lib.updateManyAttrsByPath subUpdates prev.${topKey}
            ))
        ];
    }

    (lib.mkIf cfg.enable (lib.mkMerge [
      {
        nix.settings.extra-sandbox-paths = [cfg.cacheDir];

        environment.etc."kache/config.toml".text = ''
          [cache]
          local_max_size = "${cfg.cacheSize}"
        '';

        environment.systemPackages = [
          (pkgs.writeShellScriptBin "nix-kache" ''
            umask 000
            export KACHE_CACHE_DIR="${cfg.cacheDir}"
            export KACHE_MAX_SIZE="${cfg.cacheSize}"
            export KACHE_HOST_CONFIG="/etc/kache/config.toml"
            exec ${lib.getExe (
              if cfg.package != null
              then cfg.package
              else pkgs.kache
            )} "$@"
          '')
        ];
      }

      (lib.optionalAttrs isNixOS {
        systemd.tmpfiles.rules = [
          "d ${cfg.cacheDir} 1777 root root -"
        ];
      })

      (lib.optionalAttrs isDarwin {
        system.activationScripts.postActivation.text = ''
          mkdir -p "${cfg.cacheDir}"
          chmod 1777 "${cfg.cacheDir}"
        '';
      })
    ]))
  ];
}
