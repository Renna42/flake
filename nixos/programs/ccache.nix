{config, ...}: {
  programs.ccache = {
    enable = true;
    packageNames = [];
  };

  nix.settings.extra-sandbox-paths = [
    config.programs.ccache.cacheDir
  ];

  nixpkgs.overlays = [
    (final: prev: {
      ccacheWrapper = prev.ccacheWrapper.override {
        extraConfig = ''
          export CCACHE_COMPRESS=1
          export CCACHE_DIR="${config.programs.ccache.cacheDir}"
          export CCACHE_UMASK=000
          export CCACHE_SLOPPINESS=random_seed,include_file_mtime,time_macros
        '';
      };
    })
  ];

  # auto-allocate-uids require this
  systemd.tmpfiles.rules = [
    "d ${config.programs.ccache.cacheDir} 0777 root root -"
  ];
}
