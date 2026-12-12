{
  lib,
  pkgs,
  unstablePkgs,
  ...
}: {
  imports = [
    ../idapro
  ];

  home.packages = with unstablePkgs;
    [
      (binwalk.override {
        enableUnfree = true;
      })
    ]
    ++ (lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
      detect-it-easy
      renna.ida-pro
    ]);
}
