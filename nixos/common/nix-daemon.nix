{lib, ...}: {
  nix = {
    daemonIOSchedClass = lib.mkDefault "idle";
    daemonCPUSchedPolicy = lib.mkDefault "idle";
    daemonIOSchedPriority = 7;
    nrBuildUsers = 0;

    gc.randomizedDelaySec = "1h";

    settings = {
      auto-allocate-uids = true;
      build-dir = "/var/cache/nix";
      experimental-features = [
        "auto-allocate-uids"
        "cgroups"
      ];
      use-cgroups = true;
    };
  };

  nixpkgs.config.permittedInsecurePackages = [
    "ventoy-1.1.18"
  ];

  systemd.services.nix-daemon.serviceConfig = {
    CacheDirectory = "nix";
    Nice = 19;
    OOMScoreAdjust = 250;
  };

  systemd.timers.nix-gc.timerConfig.Persistent = lib.mkForce "false";

  # always use the daemon, even executed with root
  environment.variables.NIX_REMOTE = "daemon";
}
