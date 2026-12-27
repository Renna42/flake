{
  inputs,
  lib,
  pkgs,
  overlays,
  ...
}: let
  allowedUsers = [
    (
      if pkgs.stdenv.hostPlatform.isDarwin
      then "@admin"
      else "@wheel"
    )
    "root"
  ];
in {
  services.angrr = {
    enable = true;
    period = "14d";
  };

  nix = {
    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };
    optimise.automatic = true;
    channel.enable = false;

    settings = {
      accept-flake-config = true;
      allowed-users = lib.mkForce allowedUsers;
      auto-optimise-store = true;
      builders-use-substitutes = true;
      connect-timeout = 5;
      download-buffer-size = 1024 * 1024 * 1024;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      fallback = true;
      keep-going = true;
      keep-outputs = true;
      log-lines = 25;
      max-free = 1000 * 1000 * 1000;
      min-free = 128 * 1000 * 1000;
      trusted-users = allowedUsers;
      warn-dirty = false;
      use-xdg-base-directories = true;
      extra-substituters = [
        # keep-sorted start
        "https://cache.lantian.pub/lantian"
        "https://cache.nixos-cuda.org"
        "https://catppuccin.cachix.org"
        "https://devenv.cachix.org"
        "https://linyinfeng.cachix.org"
        "https://nix-community.cachix.org"
        "https://nix-gaming.cachix.org"
        # keep-sorted end
      ];
      extra-trusted-public-keys = [
        # keep-sorted start case=no
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "linyinfeng.cachix.org-1:sPYQXcNrnCf7Vr7T0YmjXz5dMZ7aOKG3EqLja0xr9MM="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
        # keep-sorted end
      ];
    };
  };

  nixpkgs = {
    inherit overlays;
    flake.source = inputs.nixpkgs.outPath;
    config = {
      allowUnfree = true;
      android_sdk.accept_license = true;
    };
  };
}
