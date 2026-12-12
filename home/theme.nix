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

  stylix = {
    enable = true;
    # Will be confilcting when defined in osConfig
    overlays.enable = lib.mkForce (!pkgs.stdenv.hostPlatform.isDarwin);
    image = pkgs.fetchurl {
      url = "https://pixiv.cat/134506443.png";
      hash = "sha256-ddDh9emHkiga0KUw7JlZyG/C4k9kKe5M9l9b/0YhMrg=";
    };
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-${config.catppuccin.flavor}.yaml";
    opacity.terminal = 0.8;
    fonts = {
      sizes = {
        applications = 14;
        terminal = 12;
      };
      serif = {
        package = pkgs.noto-fonts-cjk-serif;
        name = "Noto Serif CJK SC";
      };
      sansSerif = {
        package = pkgs.huaweiPackages.harmonyos-sans-sc-vf;
        name = "HarmonyOS Sans SC";
      };
      monospace = {
        package = pkgs.maple-mono.Normal-NF-CN-unhinted;
        name = "Maple Mono Normal NF CN";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };
    icons = {
      enable = pkgs.stdenv.hostPlatform.isLinux;
      package = pkgs.fluent-icon-theme;
      dark = "Fluent";
      light = "Fluent";
    };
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
