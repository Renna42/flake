{
  lib,
  pkgs,
  hostname,
  ...
}: {
  imports = [
    ./brew.nix
    ./proxy.nix
    ./mirrors.nix
    ./preferences.nix
    ./kache.nix

    ./renna.nix
  ];

  environment.systemPackages = with pkgs; [
    git
    openssh
  ];

  renna = {
    enableMirrorSubstituter = true;
  };

  networking = {
    hostName = hostname;
    computerName = hostname;
  };

  security = {
    pam.services.sudo_local = {
      touchIdAuth = true;
      reattach = true;
    };
    pki.certificateFiles = [
      "${pkgs.dn42-cacert}/etc/ssl/certs/dn42-ca.crt"
    ];
  };

  # Create /etc/zshrc that loads the nix-darwin environment
  programs.zsh.enable = true;

  programs.fish = {
    enable = true;
    useBabelfish = true;
  };

  environment.shells = with pkgs; [
    zsh
    fish
  ];

  services.tailscale.enable = true;

  environment.etc."nsmb.conf".text = ''
    [default]
    signing_required=no
    streams=yes
    soft=yes
    protocol_vers_map=6
    mc_on=yes
    mc_prefer_wired=yes
  '';

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-darwin";
  system.stateVersion = 6;
}
