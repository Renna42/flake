{
  config,
  lib,
  pkgs,
  ...
}: let
  commonShellAliases = {
    # keep-sorted start
    co = "codium .";
    icat = "kitten icat";
    issh = "kitten ssh";
    nvfetcher = "nvfetcher -k ${config.sops.templates."nvchecker-keys.toml".path}";
    tree = "tre";
    # keep-sorted end
  };

  dtCopy =
    if pkgs.stdenv.hostPlatform.isDarwin
    then "pbcopy"
    else "${pkgs.wl-clipboard}/bin/wl-copy";

  posixShellAliases =
    commonShellAliases
    // {
      dt = "${pkgs.coreutils}/bin/date --iso-8601=seconds | tee /dev/stderr | ${dtCopy}";
    };

  posixEnvInit = ''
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
    export PAGER="moor"
  '';
in {
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    enableTransience = true;
  };

  home.file."${config.xdg.configHome}/starship.toml".source = lib.mkForce ./starship.toml;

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
    shellAliases =
      commonShellAliases
      // {
        dt = "${pkgs.coreutils}/bin/date --iso-8601=seconds | tee /dev/stderr | fish_clipboard_copy";
      };
  };

  programs.bash = {
    enable = true;
    enableCompletion = true;
    historySize = 50000;
    historyFileSize = 50000;
    historyControl = [
      "ignoreboth"
      "erasedups"
    ];
    shellAliases = posixShellAliases;
    initExtra = ''
      ${posixEnvInit}
      eval "$(${lib.getExe pkgs.devenv} hook bash)"
    '';
  };

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 50000;
      save = 50000;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
    };
    oh-my-zsh = {
      enable = true;
      plugins = ["git"];
    };
    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];
    shellAliases = posixShellAliases;
    initContent = ''
      ${posixEnvInit}

      # Expand "..." to "../.." like fish puffer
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
