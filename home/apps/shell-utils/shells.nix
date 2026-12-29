{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv) hostPlatform;

  # Plain ASCII preset for fallback bash sessions without Nerd Fonts
  starshipPlainConfig = pkgs.runCommandLocal "starship-plain.toml" {} ''
    ${lib.getExe pkgs.starship} preset plain-text-symbols -o $out
  '';

  envInit = ''
    GITHUB_TOKEN="$(gh auth token 2>/dev/null || true)"
    if [ -n "$GITHUB_TOKEN" ]; then
      export GITHUB_TOKEN
      # for nix
      export NIX_CONFIG="extra-access-tokens = github.com=$GITHUB_TOKEN"
      # for nvchecker
      export NVCHECKER_GITHUB_TOKEN="$GITHUB_TOKEN"
      # for homebrew
      export HOMEBREW_GITHUB_API_TOKEN="$GITHUB_TOKEN"
    fi
    # for nixpkgs-review
    export GITHUB_TOKEN_CMD="gh auth token"
  '';
in {
  home.packages =
    [
      pkgs.nix-zsh-completions
      pkgs.zsh-forgit
    ]
    ++ lib.optionals hostPlatform.isLinux [pkgs.wl-clipboard];

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    enableTransience = true;
  };

  home.file."${config.xdg.configHome}/starship.toml".source = lib.mkForce ./starship.toml;

  programs.bash = {
    enable = true;
    enableCompletion = true;
    historySize = 50000;
    historyFileSize = 50000;
    historyControl = [
      "ignoreboth"
      "erasedups"
    ];
    initExtra = ''
      export STARSHIP_CONFIG="${starshipPlainConfig}"
      ${envInit}
      eval "$(${lib.getExe pkgs.devenv} hook bash)"
    '';
  };

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;
    history = {
      size = 50000;
      save = 50000;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
    };
    oh-my-zsh = {
      enable = true;
      plugins =
        [
          # keep-sorted start
          "bgnotify"
          "copybuffer"
          "copyfile"
          "copypath"
          "dirhistory"
          "extract"
          "fancy-ctrl-z"
          "git"
          "safe-paste"
          "sudo"
          # keep-sorted end
        ]
        ++ lib.optionals hostPlatform.isDarwin ["macos"]
        ++ lib.optionals hostPlatform.isLinux ["systemd"];
    };
    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
      {
        name = "zsh-autopair";
        src = pkgs.zsh-autopair;
        file = "share/zsh/zsh-autopair/autopair.zsh";
      }
      {
        name = "zsh-forgit";
        src = pkgs.zsh-forgit;
        file = "share/zsh/zsh-forgit/forgit.plugin.zsh";
      }
      {
        name = "zsh-you-should-use";
        src = pkgs.zsh-you-should-use;
        file = "share/zsh/plugins/you-should-use/you-should-use.plugin.zsh";
      }
    ];
    shellAliases = {
      # keep-sorted start
      co = "codium .";
      dt = "${pkgs.coreutils}/bin/date --iso-8601=seconds | tee /dev/stderr | clipcopy";
      icat = "kitten icat";
      issh = "kitten ssh";
      nvfetcher = "nvfetcher -k ${config.sops.templates."nvchecker-keys.toml".path}";
      tree = "tre";
      # keep-sorted end
    };
    initContent = ''
      # Avoid inheriting bash's plain-text STARSHIP_CONFIG
      unset STARSHIP_CONFIG
      ${envInit}

      zstyle ':fzf-tab:complete:cd:*' fzf-preview '${lib.getExe pkgs.lsd} -1 --color=always $realpath'
      zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview '${lib.getExe pkgs.lsd} -1 --color=always $realpath'

      # Expand "..." to "../.."
      _expand_dots() {
        if [[ $LBUFFER == *.. ]]; then
          LBUFFER+="/.."
        else
          LBUFFER+="."
        fi
      }
      zle -N _expand_dots
      bindkey "." _expand_dots

      eval "$(${lib.getExe pkgs.devenv} hook zsh)"
    '';
  };
}
