{
  lib,
  pkgs,
  ...
}: {
  programs.gpg = {
    enable = true;
    # https://github.com/nix-community/home-manager/issues/5383, shame on you!
    settings = lib.mkForce {
      ask-cert-level = true;
      keyserver-options = [
        "no-self-sigs-only"
        "no-import-clean"
      ];
      armor = true;
    };
    scdaemonSettings = {
      disable-ccid = true;
      pcsc-shared = true;
    };
    dirmngrSettings = {
      keyserver = "hkps://keyserver.ubuntu.com";
      # https://github.com/rvm/rvm/issues/4215#issuecomment-435228758
      disable-ipv6 = true;
    };
  };

  services.gpg-agent = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    pinentry.package = pkgs.pinentry-qt;
  };
}
