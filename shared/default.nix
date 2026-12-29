{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./do-not-track.nix
    ./kache.nix
    ./mirror.nix
    ./nix-daemon.nix
    ./packages.nix
    ./shells.nix
    ./stylix.nix
  ];

  time.timeZone = lib.mkDefault "Asia/Shanghai";

  security.pki.certificateFiles = [
    "${pkgs.dn42-cacert}/etc/ssl/certs/dn42-ca.crt"
  ];
}
