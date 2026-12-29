{
  osConfig,
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv) hostPlatform;
  inherit (config.lib.stylix) colors;
  toBgr = key: "0x${colors."${key}-hex-b"}${colors."${key}-hex-g"}${colors."${key}-hex-r"}";

  rimeConfig =
    if hostPlatform.isDarwin
    then "Library/Rime"
    else if config.i18n.inputMethod.type == "fcitx5"
    then ".local/share/fcitx5/rime"
    else throw "Unsupported input method type: ${config.i18n.inputMethod.type}";

  installationCustom = pkgs.writeText "rime-installation-custom.yaml" ''
    sync_dir: "${config.home.homeDirectory}/.rime-sync"
    installation_id: "${osConfig.networking.hostName}"
  '';

  rimeData = pkgs.renna.rime-data.override {
    rime-renna-custom = pkgs.renna.rime-renna-custom.override {
      sansSerifFont = config.stylix.fonts.sansSerif.name;
      monospaceFont = config.stylix.fonts.monospace.name;
      squirrelColorScheme = {
        name = colors.scheme-name;
        back_color = toBgr "base11";
        border_color = toBgr "base10";
        text_color = toBgr "base05";
        label_color = toBgr "base04";
        candidate_text_color = toBgr "base05";
        hilited_back_color = toBgr "base0E";
        hilited_candidate_text_color = toBgr "base00";
        hilited_candidate_label_color = toBgr "base02";
        hilited_text_color = toBgr "base0B";
        hilited_comment_text_color = toBgr "base02";
        comment_text_color = toBgr "base04";
      };
    };
  };

  fcitx5-rime-with-addons =
    (pkgs.fcitx5-rime.override {inherit (rimeData) rimeDataPkgs;}).overrideAttrs
    (old: {
      # Prebuild schema data
      postInstall =
        (old.postInstall or "")
        + ''
          export GLOG_logtostderr=1

          for F in $out/share/rime-data/*.schema.yaml; do
            rime_deployer --compile "$F" $out/share/rime-data $out/share/rime-data $out/share/rime-data/build
          done
        '';
    });
in {
  i18n.inputMethod.fcitx5.addons = lib.mkIf hostPlatform.isLinux [
    fcitx5-rime-with-addons
  ];

  home.activation.patchRimeInstallation = lib.hm.dag.entryAfter ["writeBoundary"] ''
    target="${config.home.homeDirectory}/${rimeConfig}/installation.yaml"
    if [ -e "$target" ]; then
      ${lib.getExe pkgs.yq-go} eval-all 'select(fileIndex == 0) * select(fileIndex == 1)' "$target" ${installationCustom} --inplace
    fi
  '';

  home.file.${rimeConfig} = lib.mkIf hostPlatform.isDarwin {
    source = "${rimeData}/share/rime-data";
    recursive = true;
  };
}
