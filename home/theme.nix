{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv) hostPlatform;
in {
  catppuccin = {
    enable = true;
    autoEnable = false;
    flavor = "macchiato";
  };

  # stylix.icons is not available on nix-darwin, so configure it in Home Manager
  stylix.icons = {
    enable = hostPlatform.isLinux;
    package = pkgs.fluent-icon-theme;
    dark = "Fluent";
    light = "Fluent";
  };

  home.activation = lib.mkIf hostPlatform.isDarwin {
    "setWallpaper" = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [ ! -f "${config.stylix.image}" ]; then
        echo Wallpaper file "${config.stylix.image}" not found.
        exit -1
      fi
      /usr/bin/osascript <<EOF
        tell application "System Events"
          tell every desktop
            set picture to "${config.stylix.image}"
          end tell
        end tell
      EOF
    '';
  };
}
