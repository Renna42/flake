{
  inputs,
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkIf config.stylix.enable {
    stylix = {
      image = pkgs.fetchurl {
        url = "https://pixiv.cat/134506443.png";
        hash = "sha256-ddDh9emHkiga0KUw7JlZyG/C4k9kKe5M9l9b/0YhMrg=";
      };
      polarity = "dark";
      base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base24/catppuccin-macchiato.yaml";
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
    };
  };
}
