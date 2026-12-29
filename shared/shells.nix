{
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv) hostPlatform;
in {
  programs.bash =
    {
      completion.enable = true;
    }
    // lib.optionalAttrs hostPlatform.isDarwin {
      enable = true;
    };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    histSize = 50000;
  };

  programs.fish = {
    enable = true;
    useBabelfish = true;
    shellInit = "set -g fish_greeting";
  };

  environment = {
    shells = with pkgs; [
      bashInteractive
      zsh
      fish
    ];
    variables = {
      PAGER = "moor";
    };
  };
}
