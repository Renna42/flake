{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../idapro
  ];

  home.packages = with pkgs;
    [
      (binwalk.override {
        enableUnfree = true;
      })
      dtc
    ]
    ++ (lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
      detect-it-easy
    ]);
}
