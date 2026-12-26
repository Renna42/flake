{lib}: let
  isAvailable = hostPlatform: p:
    !(p.meta.broken or false) && lib.meta.availableOn hostPlatform p;

  filter = hostPlatform: attrs:
    lib.pipe attrs [
      (lib.filterAttrs (
        _: v:
          (lib.isDerivation v && isAvailable hostPlatform v)
          || (v.recurseForDerivations or false)
      ))
      (lib.mapAttrs (
        _: v:
          if v.recurseForDerivations or false
          then filter hostPlatform v
          else v
      ))
    ];
in
  pkgs: path: extraArgs:
    filter pkgs.stdenv.hostPlatform (pkgs.callPackage path extraArgs)
