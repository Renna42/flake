{
  config,
  lib,
  pkgs,
  ...
}: {
  catppuccin = {
    enable = true;
    autoEnable = false;
    flavor = "macchiato";
  };

  # stylix.icons is not available on nix-darwin, so configure it in Home Manager
  stylix.icons = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    package = pkgs.fluent-icon-theme;
    dark = "Fluent";
    light = "Fluent";
  };

  home.activation = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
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
