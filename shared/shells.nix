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

  environment = {
    shells = with pkgs; [
      bashInteractive
      zsh
    ];
    variables = {
      PAGER = "moor";
    };
  };
}
