{
  formats,
  lib,
  linkFarm,
  writeText,
  sansSerifFont ? "HarmonyOS Sans SC",
  monospaceFont ? "Maple Mono Normal NF CN",
  squirrelColorScheme ? {
    name = "Catppuccin Macchiato";
    back_color = "0x261918";
    border_color = "0x30201E";
    text_color = "0xF5D3CA";
    label_color = "0x78605B";
    candidate_text_color = "0xF5D3CA";
    hilited_back_color = "0xF6A0C6";
    hilited_candidate_text_color = "0x3A2724";
    hilited_candidate_label_color = "0x4F3A36";
    hilited_text_color = "0x95DAA6";
    hilited_comment_text_color = "0x4F3A36";
    comment_text_color = "0x78605B";
  },
}: let
  yaml = formats.yaml {};

  makeDict = name: dicts: ''
    # Rime dictionary
    # encoding: utf-8

    ---
    name: ${name}
    version: "1.0"
    sort: by_weight
    use_preset_vocabulary: false
    import_tables:
    ${lib.concatMapStringsSep "\n" (d: "  - ${d}") dicts}
    ...
  '';
in
  linkFarm "rime-renna-custom" {
    "share/rime-data/default.custom.yaml" = yaml.generate "default.custom.yaml" {
      patch = {
        schema_list = [{schema = "rime_mint";}];
      };
    };

    "share/rime-data/rime_mint.custom.yaml" = yaml.generate "rime_mint.custom.yaml" {
      patch = {
        "grammar/language" = "wanxiang-lts-zh-hans";
        "grammar/collocation_max_length" = 8;
        "grammar/collocation_min_length" = 2;
        "grammar/collocation_penalty" = -16;
        "grammar/non_collocation_penalty" = -8;
        "grammar/weak_collocation_penalty" = -100;
        "grammar/rear_penalty" = -20;
        "speller/algebra/+" = [
          "abbrev/^([a-z]{2,}).+$/$1/"
          "derive/v/u/"
        ];
        "translator/dictionary" = "rime_mint.custom";
        "translator/contextual_suggestions" = true;
        "translator/max_homophones" = 7;
        "translator/max_homographs" = 7;
      };
    };

    "share/rime-data/rime_mint.custom.dict.yaml" = writeText "rime_mint.custom.dict.yaml" (
      makeDict "rime_mint.custom" [
        "dicts/custom_renna"
        "dicts/canton_places"
        "dicts/CustomPinyinDictionary"
        "dicts/moe"
        "dicts/zhwiki"
        "dicts/rime_mint.chars"
        "dicts/rime_mint.base"
        "dicts/rime_mint.correlation"
        "dicts/rime_mint.compatible"
        "dicts/rime_mint.ext"
        "dicts/other_kaomoji"
        "dicts/rime_ice.others"
      ]
    );

    "share/rime-data/dicts/custom_renna.dict.yaml" = ./custom_renna.dict.yaml;
    "share/rime-data/dicts/canton_places.dict.yaml" = ./canton_places.dict.yaml;

    "share/rime-data/squirrel.custom.yaml" = yaml.generate "squirrel.custom.yaml" {
      patch = {
        style = {
          inline_preedit = true;
          color_scheme = "stylix";
          color_scheme_dark = "stylix";
          candidate_list_layout = "linear";

          candidate_format = "%c %@ ";
          corner_radius = 6;
          hilited_corner_radius = 5;
          line_spacing = 8;
          border_height = 1;
          border_width = 1;
          show_paging = true;
          font_face = sansSerifFont;
          font_point = 17;
          label_font_face = monospaceFont;
          label_font_point = 13;
          comment_font_face = sansSerifFont;
        };
        preset_color_schemes = {
          stylix = squirrelColorScheme;
        };
      };
    };

    "share/rime-data/weasel.custom.yaml" = yaml.generate "weasel.custom.yaml" {
      patch = {
        show_notifications = false;
        style = {
          color_scheme = "steam";
          color_scheme_dark = "steam";
          font_face = "MiSans, MiSans L3, Segoe UI Emoji:30:39, Segoe UI Emoji:23:23, Segoe UI Emoji:2a:2a, Segoe UI Emoji:fe0f:fe0f, Segoe UI Emoji:20e3:20e3, Microsoft YaHei, SF Pro, Segoe UI Emoji, Noto Color Emoji";
          label_font_face = "Fira Code";
          comment_font_face = "MiSans, MiSans L3";
          comment_font_point = 12;
          inline_preedit = true;
          horizontal = true;
          "layout/corner_radius" = 5;
        };
      };
    };

    # placeholder
    "share/rime-data/essay.txt" = writeText "essay.txt" "";
  }
