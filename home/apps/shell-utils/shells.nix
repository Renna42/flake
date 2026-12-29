{
  config,
  lib,
  pkgs,
  ...
}: let
  dtCopy =
    if pkgs.stdenv.hostPlatform.isDarwin
    then "pbcopy"
    else "${pkgs.wl-clipboard}/bin/wl-copy";

  shellAliases = {
    # keep-sorted start
    co = "codium .";
    dt = "${pkgs.coreutils}/bin/date --iso-8601=seconds | tee /dev/stderr | ${dtCopy}";
    icat = "kitten icat";
    issh = "kitten ssh";
    nvfetcher = "nvfetcher -k ${config.sops.templates."nvchecker-keys.toml".path}";
    tree = "tre";
    # keep-sorted end
  };

  # Aliases from fishPlugins.plugin-git that differ from oh-my-zsh's git plugin
  zshGitAliases = {
    "gclean!" = "git clean -dfx";
    gcod = "git checkout $(git_develop_branch)";
    gcom = "git checkout $(git_main_branch)";
    "gp!" = "git push --force-with-lease";
    gup = "git pull --rebase";
    gupa = "git pull --rebase --autostash";
  };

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
  home.packages = [
    pkgs.nix-zsh-completions
    pkgs.zsh-forgit
  ];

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
    inherit shellAliases;
    initExtra = ''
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
    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];
    shellAliases = shellAliases // zshGitAliases;
    initContent = ''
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

      # Load individual oh-my-zsh plugin scripts directly instead of oh-my-zsh.sh
      source ${pkgs.oh-my-zsh}/share/oh-my-zsh/lib/git.zsh
      source ${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/git/git.plugin.zsh

      source ${pkgs.zsh-defer}/share/zsh-defer/zsh-defer.plugin.zsh
      _load_gh_env() {
        ${envInit}
      }
      zsh-defer _load_gh_env
      zsh-defer source ${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/sudo/sudo.plugin.zsh
      zsh-defer source ${pkgs.oh-my-zsh}/share/oh-my-zsh/plugins/extract/extract.plugin.zsh
      zsh-defer source ${pkgs.zsh-autopair}/share/zsh/zsh-autopair/autopair.zsh
      zsh-defer source ${pkgs.zsh-forgit}/share/zsh/zsh-forgit/forgit.plugin.zsh
      zsh-defer source ${pkgs.zsh-you-should-use}/share/zsh/plugins/you-should-use/you-should-use.plugin.zsh
      zsh-defer -c 'eval "$(${lib.getExe pkgs.devenv} hook zsh)"'
    '';
  };
}
