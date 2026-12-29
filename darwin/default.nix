{
  lib,
  pkgs,
  unstablePkgs,
  hostname,
  ...
}: {
  imports = [
    ./brew.nix
    ./proxy.nix
    ./preferences.nix
    ./kache.nix

    ./renna.nix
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

  services.tailscale = {
    enable = true;
    package = unstablePkgs.tailscale;
  };

  services.jankyborders = {
    enable = true;
    hidpi = true;
    style = "round";
    width = 4.0;
    blur_radius = 4.0;
    whitelist = ["kitty"];
  };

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
