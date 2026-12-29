{
  lib,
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

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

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
