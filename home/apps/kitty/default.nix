{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  mod =
    if isDarwin
    then "cmd"
    else "ctrl+shift";
  shiftMod =
    if isDarwin
    then "cmd+shift"
    else "ctrl+shift";
  winMod =
    if isDarwin
    then "cmd"
    else "ctrl+alt";
  clickMod =
    if isDarwin
    then "cmd"
    else "ctrl";
in {
  programs.kitty = {
    enable = true;
    package =
      if !isDarwin
      then pkgs.kitty
      else null;
    enableGitIntegration = true;
    shellIntegration = {
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };

    keybindings = {
      "${winMod}+[" = "previous_window";
      "${winMod}+]" = "next_window";
      "${shiftMod}+[" = "previous_tab";
      "${shiftMod}+]" = "next_tab";
      "${mod}+t" = "new_tab_with_cwd";
      "${shiftMod}+n" = "new_os_window_with_cwd";
      "${shiftMod}+w" = "close_window";
      "${shiftMod}+d" = "launch --location=vsplit --cwd=current";
      "${shiftMod}+r" = "launch --location=hsplit --cwd=current";
      "${shiftMod}+h" = "show_scrollback";
    };
    mouseBindings = {
      "left click" = "ungrabbed no-op";
      "${clickMod}+left click" = "grabbed,ungrabbed mouse_click_url";
    };

    settings =
      {
        # keep-sorted start
        background_blur = 20;
        confirm_os_window_close = 0;
        draw_minimal_borders = true;
        dynamic_background_opacity = true;
        enable_audio_bell = false;
        enabled_layouts = "splits";
        inactive_text_alpha = 0.85;
        input_delay = 0;
        repaint_delay = 6; # Handle 165 Hz display
        resize_in_steps = true;
        scrollback_lines = 10000;
        scrollback_pager = lib.getExe pkgs.moor;
        strip_trailing_spaces = "smart";
        sync_to_monitor = true;
        tab_bar_edge = "top";
        tab_bar_min_tabs = 2;
        tab_bar_style = "powerline";
        tab_powerline_style = "slanted";
        window_border_width = "1.5pt";
        window_padding_width = 10;
        # keep-sorted end
      }
      // lib.optionalAttrs isDarwin {
        # keep-sorted start
        macos_option_as_alt = "left";
        macos_quit_when_last_window_closed = true;
        macos_titlebar_color = config.lib.stylix.colors.withHashtag.base11;
        # keep-sorted end
      };
  };
}
