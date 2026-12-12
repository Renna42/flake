{
  lib,
  config,
  inputs,
  pkgs,
  ...
} @ osSpecialArgs: let
  username = "renna";
in {
  options = {
    renna.homeManager = {
      enable = lib.mkEnableOption "Enable home-manager for Renna Z.";
      modules = lib.mkOption {
        type = with lib.types; listOf raw;
        default = [];
        description = "home-manager modules for Renna Z.";
      };
    };
  };

  config = {
    users.users.${username} = {
      isNormalUser = true;
      description = "Renna";
      extraGroups = [
        # keep-sorted start
        "dialout"
        "i2c"
        "input"
        "networkmanager"
        "systemd-journal"
        "tss"
        "users"
        "wheel"
        # keep-sorted end
      ];
      shell =
        if config.renna.homeManager.enable
        then pkgs.fish
        else pkgs.bashInteractive;
      initialHashedPassword = "$y$j9T$KHYs8lBhE5S.gupM7N/QE/$zurxi/XMT5n6aACZu9tz3RBLBQ6Ge/eCUwODOjRMqe0";
      openssh.authorizedKeys.keys = [
        (lib.concatStrings [
          "ssh-rsa "
          "AAAAB3NzaC1yc2EAAAADAQABAAACAQCVIAiB6Zh71T3xcVtotqw3IPo7Ao58EFvthivpKiIPVhr3"
          "I0r2tDwPdXz4+ss1FM2/JzXu7MOQiHSfXNghECG7FKU2hD55R690p9Zi8Hv6/W1NsGP0oIKaC2LC"
          "DX9OMev/vx05ikgTnX5zsAmgemB91Lkb8LMDJ6GbPZwrNqnHySKXEniFCG4n4koWs0SXkjqc6iGN"
          "Sl2FSRAK1J+9RhFkFmVWBJZ3F6ZQMF34rSu2F1t2JOvz1wN+gvFBzB3YkYrLzDat+MbTaPa0BLng"
          "dFdjp07ilvzl88V6spfKMPx8/8DDjnlSzoZXi8LWI23pDOrXZck3klSPs7BTfQvzengS0Z9iImAp"
          "Zrt2RHHNL8uktsd4/V5rTXAftIRSNh5SoyYG0xkszULSJpsVvXcQdMfQ8uM4piYOZ+kK4T9S87+X"
          "mFBSMyoeHEHrSC2tyxFqUwg6p5HwzeB4vxupjPCeVObVHXmlCjwiJx1J33CUO7D36L+hmCip0Yru"
          "P0D/kW59r9kFwhIt1sA7zj+oKS3lXvJpVSIuSKU90Onx++QhsQpA4hOpwFjruhyN9+C0NNWT2Y9k"
          "pTeVYqn0wzAFDKcT8Rq2r1nklDDp6EeGYMGj9o21TJIHGEIvoTeHeTVPW8i2g5pWy1oJkbxZ3DmV"
          "jDfPAMzLC4sypVx5RAcptLbDBiN08w=="
        ])
      ];
    };

    programs.fish = lib.mkIf config.renna.homeManager.enable {
      enable = true;
      useBabelfish = true;
    };

    home-manager = lib.mkIf config.renna.homeManager.enable {
      sharedModules = [
        inputs.catppuccin.homeModules.catppuccin
        inputs.sops-nix.homeManagerModules.sops
      ];
      users."${username}".imports =
        [
          ../../../home/linux-desktop.nix
        ]
        ++ config.renna.homeManager.modules;
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-bak";
      extraSpecialArgs = {
        inherit
          (osSpecialArgs)
          inputs
          hostname
          overlays
          unstablePkgs
          secretsPath
          assetsPath
          ;
        inherit username;
      };
    };

    nix.settings = {
      allowed-users = [username];
      trusted-users = [username];
    };
  };
}
