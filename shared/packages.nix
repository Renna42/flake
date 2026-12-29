{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    # keep-sorted start
    bashInteractive
    curl
    dnsutils
    duf
    dust
    fastfetch
    file
    git
    htop
    inetutils
    moor
    nexttrace
    nmap
    openssh
    pv
    vim
    wget
    yq-go
    # keep-sorted end
  ];
}
