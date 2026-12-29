{
  inputs,
  lib,
  pkgs,
  unstablePkgs,
  ...
}: let
  inherit (pkgs.stdenv) hostPlatform;
in {
  imports = [
    inputs.betterfox-nix.homeModules.betterfox
    # keep-sorted start
    ./extensions.nix
    ./policies.nix
    ./preferences.nix
    ./search.nix
    # keep-sorted end
  ];

  programs.firefox = {
    enable = true;
    package =
      if hostPlatform.isLinux
      then unstablePkgs.firefox
      else null;
    languagePacks = lib.optionals hostPlatform.isLinux [
      "zh-CN"
      "en-US"
    ];
    darwinDefaultsId = "org.mozilla.firefox";

    betterfox = {
      enable = true;
      profiles.renna.settings = {
        securefox = {
          enable = true;
          # Required by AdNauseam
          tracking-protection."browser.contentblocking.category".value = "standard";
          disk-avoidance."browser.cache.disk.enable".value = true;
        };

        peskyfox.enable = true;
      };
    };

    profiles.renna = {
      id = 0;
      isDefault = true;
      name = "Renna";
    };
  };

  stylix.targets.firefox.enable = false;
  catppuccin.firefox.enable = true;

  home.sessionVariables = lib.optionalAttrs hostPlatform.isLinux {
    MOZ_X11_EGL = "1";
    MOZ_USE_XINPUT2 = "1";
    MOZ_DISABLE_RDD_SANDBOX = "1";
  };
}
