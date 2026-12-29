_: {
  programs.firefox.policies.Preferences = {
    # keep-sorted start
    "browser.aboutConfig.showWarning" = false;
    "browser.ctrlTab.sortByRecentlyUsed" = true;
    "browser.quitShortcut.disabled" = true;
    "browser.safebrowsing.malware.enabled" = false;
    "browser.safebrowsing.phishing.enabled" = false;
    "browser.tabs.unloadTabInContextMenu" = true;
    "browser.urlbar.keepPanelOpenDuringImeComposition" = true;
    "extensions.autoDisableScopes" = 0; # Auto enable installed extensions
    "extensions.ml.enabled" = false;
    "extensions.update.autoUpdateDefault" = false;
    "extensions.update.enabled" = false;
    "gfx.wayland.hdr" = false; # FIXME: causes crashes
    "gfx.wayland.hdr.force-enabled" = false; # FIXME: causes crashes
    "gfx.webrender.all" = true;
    "gfx.webrender.compositor.force-enabled" = false; # FIXME: causes crashes
    "gfx.x11-egl.force-enabled" = true;
    "media.av1.enabled" = true;
    "media.ffmpeg.vaapi.enabled" = true;
    "media.hardware-video-decoding.force-enabled" = true;
    "media.hevc.enabled" = true;
    "media.hls.enabled" = true;
    "media.rdd-ffmpeg.enabled" = true;
    "security.insecure_connection_text.enabled" = true;
    "security.insecure_connection_text.pbmode.enabled" = true;
    "security.osclientcerts.autoload" = true;
    "svg.context-properties.content.enabled" = true;
    "widget.dmabuf.force-enabled" = true;
    "widget.use-xdg-desktop-portal.file-picker" = 1;
    # keep-sorted end
  };
}
