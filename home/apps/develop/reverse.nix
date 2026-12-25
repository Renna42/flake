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
      dtc
    ]
    ++ (lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
      detect-it-easy
      renna.ida-pro
    ]);
}
