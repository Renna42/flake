{
  inputs,
  config,
  lib,
  pkgs,
  unstablePkgs,
  ...
}: {
  imports = [inputs.nix-index-database.homeModules.nix-index];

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
    duf
    dust
    fastfetch
    git-msgraph
    glow
    inetutils
    moor
    nexttrace
    nix-output-monitor
    nix-update
    nixpkgs-review
    nmap
    nurl
    qrencode
    renna.fsdecrypt
    rustscan
    tre-command
    wget
    yq-go
    # keep-sorted end
  ];

  home.sessionVariables = {
    # VSCodium required this to sign commits
    SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
  };

  # Command-line Apps
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
    lfs.enable = true;
    signing = {
      key = ''
        ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGB2uuw6/tQo99cUQWzgwqP0KdPagwceBBgOYTVejhyI Renna Zhou
      '';
      format = "ssh";
      signByDefault = true;
    };
    ignores = [
      # https://www.toptal.com/developers/gitignore/api/linux,macos,windows
      # Linux
      "*~"
      # temporary files which can be created if a process still has a handle open of a deleted file
      ".fuse_hidden*"
      # KDE directory preferences
      ".directory"
      # Linux trash folder which might appear on any partition or disk
      ".Trash-*"
      # .nfs files are created when an open file is removed but is still being accessed
      ".nfs*"

      # macOS
      ".DS_Store"
      ".AppleDouble"
      ".LSOverride"
      # Icon must end with two \r
      "Icon\r\r"
      # Thumbnails
      "._*"
      # Files that might appear in the root of a volume
      ".DocumentRevisions-V100"
      ".fseventsd"
      ".Spotlight-V100"
      ".TemporaryItems"
      ".Trashes"
      ".VolumeIcon.icns"
      ".com.apple.timemachine.donotpresent"
      # Directories potentially created on remote AFP share
      ".AppleDB"
      ".AppleDesktop"
      "Network Trash Folder"
      "Temporary Items"
      ".apdisk"
      # iCloud generated files
      "*.icloud"

      # Windows
      # Windows thumbnail cache files
      "Thumbs.db"
      "Thumbs.db:encryptable"
      "ehthumbs.db"
      "ehthumbs_vista.db"
      # Dump file
      "*.stackdump"
      # Folder config file
      "[Dd]esktop.ini"
      # Recycle Bin used on file shares
      "$RECYCLE.BIN/"
      # Windows Installer files
      "*.cab"
      "*.msi"
      "*.msix"
      "*.msm"
      "*.msp"
      # Windows shortcuts
      "*.lnk"
    ];
    settings = let
      email = "is@renna.dev";
    in {
      user = {
        inherit email;
        name = "Renna Z.";
      };
      sendemail = {
        sendmailCmd = "git-msgraph";
        from = email;
      };
      credential.helper = lib.optionalString pkgs.stdenv.hostPlatform.isLinux "libsecret";
      core.autocrlf = "input";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      alias.ignore = "!gi() { curl -sL https://www.toptal.com/developers/gitignore/api/$@ ;}; gi";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      light = false;
      hyperlinks = true;
      hyperlinks-file-link-format = "vscode://file/{path}:{line}";
      true-color = "always";
      side-by-side = true;
      line-numbers = true;
    };
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    enableTransience = true;
  };

  home.file."${config.xdg.configHome}/starship.toml".source = lib.mkForce ./configs/starship.toml;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # https://github.com/k4yt3x/ssh_config
    settings = {
      "*" = {
        KexAlgorithms = [
          "mlkem768x25519-sha256"
          "sntrup761x25519-sha512"
          "sntrup761x25519-sha512@openssh.com"
        ];
        Ciphers = [
          "aes256-gcm@openssh.com"
          "aes128-gcm@openssh.com"
        ];
        MACs = [
          "hmac-sha2-512-etm@openssh.com"
          "hmac-sha2-256-etm@openssh.com"
          "umac-128-etm@openssh.com"
        ];
        Compression = false;

        HostKeyAlgorithms = [
          "ssh-mldsa44-ed25519-cert"
          "ssh-ed25519-cert-v01@openssh.com"
          "sk-ssh-ed25519-cert-v01@openssh.com"
          "rsa-sha2-512-cert-v01@openssh.com"
          "rsa-sha2-256-cert-v01@openssh.com"
          "ssh-mldsa44-ed25519"
          "ssh-ed25519"
          "sk-ssh-ed25519@openssh.com"
          "rsa-sha2-512"
          "rsa-sha2-256"
        ];
        RequiredRSASize = 3072;
        StrictHostKeyChecking = "ask";
        CheckHostIP = true;
        HashKnownHosts = true;
        VisualHostKey = true;

        PreferredAuthentications = "publickey,password";
        PubkeyAuthentication = true;
        PasswordAuthentication = true;
        KbdInteractiveAuthentication = false;

        ForwardAgent = false;
        ForwardX11 = false;
        ForwardX11Trusted = false;
        ServerAliveInterval = 60;
      };
      "github.com" = {
        ForwardAgent = true;
      };
      "git.dn42.dev" = {
        ForwardAgent = true;
      };
      "git.asnk.io" = {
        ForwardAgent = true;
      };
      "10.22.0.1" = {
        KexAlgorithms = "+curve25519-sha256";
        Ciphers = "+chacha20-poly1305@openssh.com";
        HostKeyAlgorithms = "+rsa-sha2-256";
        RequiredRSASize = 2048;
      };
    };
  };

  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
  };

  programs.fish = {
    enable = true;
    plugins = map (x: {inherit (x) name src;}) (
      with pkgs.fishPlugins; [
        plugin-git
        fzf-fish
        puffer
      ]
    );
    shellInit = "set -g fish_greeting";
    interactiveShellInit = ''
      set GITHUB_TOKEN "$(gh auth token)"
      # for nixpkgs-review
      export GITHUB_TOKEN_CMD="gh auth token"
      # for nix
      export NIX_CONFIG="extra-access-tokens = github.com=$GITHUB_TOKEN"
      # for nvchecker
      export NVCHECKER_GITHUB_TOKEN="$GITHUB_TOKEN"
      # for homebrew
      export HOMEBREW_GITHUB_API_TOKEN="$GITHUB_TOKEN"

      export PAGER="moor"

      ${lib.getExe pkgs.devenv} hook fish | source
    '';
    shellAliases = {
      # keep-sorted start
      co = "codium .";
      dt = "${pkgs.coreutils}/bin/date --iso-8601=seconds | tee /dev/stderr | fish_clipboard_copy";
      icat = "kitten icat";
      issh = "kitten ssh";
      nvfetcher = "nvfetcher -k ${config.sops.templates."nvchecker-keys.toml".path}";
      tree = "tre";
      # keep-sorted end
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings = {
      git_protocol = "https";
    };
  };

  programs.tirith = {
    enable = true;
    package = unstablePkgs.tirith;
    enableFishIntegration = true;
    allowlist = [
      "raw.githubusercontent.com"
      "homebrew.bintray.com"
      "get.docker.com"
    ];
    # https://github.com/sheeki03/tirith/blob/main/crates/tirith/assets/policy_templates/individual.yaml
    policy = {
      # keep-sorted start block=yes
      allow_bypass_env = true;
      allow_bypass_env_noninteractive = false;
      fail_mode = "open";
      package_policy = {
        # keep-sorted start
        block_aggregate_score = 76;
        block_dependency_confusion = true;
        block_install_scripts_for_unknown_packages = true;
        block_not_found = false;
        block_osv_min_cvss = 7.0;
        block_repo_mismatch = false;
        block_typosquat_distance = 1;
        repo_mismatch_check_max_packages = 50;
        warn_aggregate_score = 51;
        warn_install_script_network_call = true;
        warn_low_downloads_below = 100;
        warn_newer_than_days = 14;
        # keep-sorted end
      };
      paranoia = 1;
      severity_overrides = {
        # keep-sorted start
        analysis_incomplete = "INFO";
        curl_pipe_shell = "INFO";
        mass_file_deletion = "MEDIUM";
        pipe_to_interpreter = "INFO";
        plain_http_to_sink = "MEDIUM";
        shortened_url = "HIGH";
        wget_pipe_shell = "INFO";
        # keep-sorted end
      };
      strict_warn = false;
      # keep-sorted end
    };
  };

  # Replace command-not-found with nix-index and comma
  programs.nix-index-database.comma.enable = true;
  programs.command-not-found.enable = false;
  programs.nix-index = {
    enable = true;
    enableFishIntegration = true;
    symlinkToCacheHome = true;
  };

  programs.lsd = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fzf.enable = true;

  programs.carapace = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.vivid = {
    enable = true;
    enableFishIntegration = true;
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

  # programs.zellij = {
  #   enable = true;
  # };

  # xdg.configFile."zellij/config.kdl".source = ./externalConfigs/zellij-config.kdl;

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
    enableFishIntegration = true;
    pinentry.package = pkgs.pinentry-qt;
  };
}
