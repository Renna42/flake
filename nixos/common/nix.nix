{
  inputs,
  lib,
  overlays,
  ...
}: let
  allowedUsers = [
    "@wheel"
    "root"
  ];
in {
  imports = [inputs.angrr.nixosModules.angrr];

  config = {
    services.angrr = {
      enable = true;
      period = "14d";
    };

    nix = {
      daemonIOSchedClass = lib.mkDefault "idle";
      daemonCPUSchedPolicy = lib.mkDefault "idle";
      daemonIOSchedPriority = 7;

      gc = {
        automatic = true;
        options = "--delete-older-than 7d";
        randomizedDelaySec = "1h";
      };
      nrBuildUsers = 0;
      optimise.automatic = true;
      settings = {
        accept-flake-config = true;
        allowed-users = lib.mkForce allowedUsers;
        auto-allocate-uids = true;
        auto-optimise-store = true;
        build-dir = "/var/cache/nix";
        builders-use-substitutes = true;
        connect-timeout = 5;
        download-buffer-size = 1024 * 1024 * 1024;
        experimental-features = [
          "nix-command"
          "flakes"
          "auto-allocate-uids"
          "cgroups"
        ];
        fallback = true;
        keep-going = true;
        keep-outputs = true;
        log-lines = 25;
        max-free = 1000 * 1000 * 1000;
        min-free = 128 * 1000 * 1000;
        trusted-users = allowedUsers;
        use-cgroups = true;
        warn-dirty = false;
        use-xdg-base-directories = true;

        # # Determinate Nix specific
        # eval-cores = 0;
        # lazy-trees = true;
      };

      channel.enable = false; # remove nix-channel related tools & configs, we use flakes instead.
    };

    nixpkgs = {
      inherit overlays;
      flake.source = inputs.nixpkgs.outPath;
      config = {
        allowUnfree = true;
        android_sdk.accept_license = true;
        permittedInsecurePackages = [
          "ventoy-1.1.18"
        ];
      };
    };

    systemd.services.nix-daemon = {
      serviceConfig = {
        CacheDirectory = "nix";
        Nice = 19;
        OOMScoreAdjust = 250;
      };
    };

    systemd.timers.nix-gc.timerConfig.Persistent = lib.mkForce "false";

    # always use the daemon, even executed  with root
    environment.variables.NIX_REMOTE = "daemon";
  };
}
