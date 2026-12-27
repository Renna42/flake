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

  flakeNixConfig = (import (inputs.self + "/flake.nix")).nixConfig or {};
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
      extra-substituters = flakeNixConfig.extra-substituters or [];
      extra-trusted-public-keys = flakeNixConfig.extra-trusted-public-keys or [];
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
