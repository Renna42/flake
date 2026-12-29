{lib, ...}: {
  imports = [
    ./do-not-track.nix
    ./kache.nix
    ./mirror.nix
    ./nix-daemon.nix
    ./packages.nix
    ./stylix.nix
  ];

  time.timeZone = lib.mkDefault "Asia/Shanghai";
}
