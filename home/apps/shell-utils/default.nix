{
  inputs,
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    inputs.nix-index-database.homeModules.nix-index
    # keep-sorted start
    ./git.nix
    ./gpg.nix
    ./shells.nix
    ./ssh.nix
    ./tirith.nix
    # keep-sorted end
  ];

  sops = {
    secrets = {
      nvchecker_github_token = {};
      cachix_auth_token = {};
    };
    templates = {
      "nvchecker-keys.toml" = {
        content = ''
          [keys]
          github = "${config.sops.placeholder.nvchecker_github_token}"
        '';
      };
      "cachix.dhall" = {
        content = lib.generators.toDhall {} {
          authToken = config.sops.placeholder.cachix_auth_token;
          hostname = "https://cachix.org";
        };
        path = "${config.home.homeDirectory}/.config/cachix/cachix.dhall";
      };
    };
  };

  home.packages = with pkgs; [
    # keep-sorted start
    aria2
    asciinema
    cachix
    chafa
    chroma
    devenv
    git-msgraph
    glow
    moor
    nix-output-monitor
    nix-update
    nixpkgs-review
    nurl
    qrencode
    renna.fsdecrypt
    rustscan
    tre-command
    # keep-sorted end
  ];

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  # Replace command-not-found with nix-index and comma
  programs.nix-index-database.comma.enable = true;
  programs.command-not-found.enable = false;
  programs.nix-index = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    symlinkToCacheHome = true;
  };

  programs.lsd = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.carapace = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  programs.vivid = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    colorMode = "24-bit";
    activeTheme = lib.mkForce "catppuccin-${config.catppuccin.flavor}";
  };

  programs.bat.enable = true;

  programs.btop.enable = true;

  programs.jq.enable = true;

  programs.ripgrep.enable = true;

  programs.fd = {
    enable = true;
    ignores = [
      ".git/"
      "node_modules/"
    ];
  };

  programs.tealdeer.enable = true;
}
