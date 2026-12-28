{
  inputs,
  config,
  lib,
  pkgs,
  unstablePkgs,
  ...
}: let
  profileName = "renna";
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  profilePath = config.programs.firefox.profiles.${profileName}.path;

  rawConfigPath = config.programs.firefox.configPath;
  firefoxConfigDir =
    if lib.hasPrefix "/" rawConfigPath
    then rawConfigPath
    else "${config.home.homeDirectory}/${rawConfigPath}";

  profileDir =
    if isDarwin
    then "${firefoxConfigDir}/Profiles/${profilePath}"
    else "${firefoxConfigDir}/${profilePath}";

  cacheDir =
    if isDarwin
    then "${config.home.homeDirectory}/Library/Caches/Firefox/Profiles/${profilePath}"
    else "${config.xdg.cacheHome}/mozilla/firefox/${profilePath}";

  extensionsHash = builtins.hashString "sha256" (
    lib.concatMapStringsSep "\n" toString
    (config.programs.firefox.profiles.${profileName}.extensions.packages or [])
  );
in {
  imports = [inputs.betterfox-nix.homeModules.betterfox];

  programs.firefox = {
    enable = true;
    package =
      if pkgs.stdenv.hostPlatform.isLinux
      then unstablePkgs.firefox
      else null;
    languagePacks =
      if pkgs.stdenv.hostPlatform.isLinux
      then [
        "zh-CN"
        "en-US"
      ]
      else [];
    darwinDefaultsId = "org.mozilla.firefox";
    betterfox = {
      enable = true;
      profiles.${profileName}.settings = {
        securefox = {
          enable = true;
          # Required by AdNauseam
          tracking-protection."browser.contentblocking.category".value = "standard";
          disk-avoidance."browser.cache.disk.enable".value = true;
        };

        peskyfox.enable = true;
      };
    };

    policies = {
      # keep-sorted start block=yes
      Certificates = {
        ImportEnterpriseRoots = true;
      };
      DisableAppUpdate = true;
      DisableFeedbackCommands = true;
      DisableFirefoxStudies = true;
      DisableProfileImport = true;
      DisableProfileRefresh = true;
      DisableSetDesktopBackground = true;
      DisableTelemetry = true;
      DisabledCiphers = {
        "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256" = false;
        "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256" = false;
        "TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256" = false;
        "TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256" = false;
        "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384" = false;
        "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384" = false;

        # Reenabled for breaking many sites
        "TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA" = false;
        "TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA" = false;
        "TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA" = false;
        "TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA" = false;
        "TLS_DHE_RSA_WITH_AES_128_CBC_SHA" = false;
        "TLS_DHE_RSA_WITH_AES_256_CBC_SHA" = false;
        "TLS_RSA_WITH_AES_128_GCM_SHA256" = false;
        "TLS_RSA_WITH_AES_256_GCM_SHA384" = false;
        "TLS_RSA_WITH_AES_128_CBC_SHA" = false;
        "TLS_RSA_WITH_AES_256_CBC_SHA" = false;
        "TLS_RSA_WITH_3DES_EDE_CBC_SHA" = false;
      };
      DisplayBookmarksToolbar = "never";
      DontCheckDefaultBrowser = true;
      FirefoxHome = {
        Highlights = false;
        Locked = true;
        Pocket = false;
        Search = true;
        Snippets = false;
        SponsoredPocket = false;
        SponsoredTopSites = false;
        TopSites = false;
      };
      HardwareAcceleration = true;
      Homepage = {
        URL = "about:home";
        Locked = true;
        StartPage = "homepage";
      };
      IPProtectionAvailable = false;
      NewTabPage = true;
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
      PasswordManagerEnabled = false;
      RequestedLocales = "zh-cn,zh,zh-tw,zh-hk,en-us,en";
      SearchBar = "unified";
      SearchEngines = {
        Remove = [
          "百度"
          "Perplexity"
        ];
      };
      SearchSuggestEnabled = true;
      ShowHomeButton = false;
      SkipTermsOfUse = true;
      UseSystemPrintDialog = true;
      UserMessaging = {
        WhatsNew = false;
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        UrlbarInterventions = false;
        SkipOnboarding = true;
        MoreFromMozilla = false;
      };
      # keep-sorted end
      ExtensionSettings = {
        # keep-sorted start block=yes case=no
        "firefox@tampermonkey.net" = {
          default_area = "navbar";
        };
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          default_area = "navbar";
        };
        "{bd311a81-4530-4fcc-9178-74006155461b}" = {
          default_area = "navbar";
        };
        # keep-sorted end
      };
      Preferences = {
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
    };
    profiles.${profileName} = {
      id = 0;
      isDefault = true;
      name = "Renna";

      extensions = {
        packages = with pkgs.firefox-addons; [
          # keep-sorted start
          adnauseam
          bewlycat
          biliflashdrop
          bitwarden-password-manager
          clearurls
          consent-o-matic
          darkreader
          dont-track-me-google1
          firefox-color
          pakkujs
          protondb-for-steam
          read-frog-open-ai-translator
          redirector
          return-youtube-dislikes
          sponsorblock
          steam-database
          tampermonkey
          tweaks-for-youtube
          ublacklist
          user-agent-string-switcher
          vineless
          # keep-sorted end
        ];
        settings = {
          "FirefoxColor@mozilla.com".force = lib.mkForce true;
        };
      };

      search = {
        force = true;
        default = "google";
        privateDefault = "google";

        engines = {
          bing.metaData.hidden = true;
          google.metaData.alias = "@g"; # builtin engines only support specifying one additional alias
        };
      };
    };
  };
  stylix.targets.firefox.enable = false;
  catppuccin.firefox.enable = true;

  home = {
    sessionVariables = {
      MOZ_X11_EGL = "1";
      MOZ_USE_XINPUT2 = "1";
      MOZ_DISABLE_RDD_SANDBOX = "1";
    };
    activation.firefoxClearAddonCache = lib.hm.dag.entryAfter ["writeBoundary"] ''
      PROFILE_DIR="${profileDir}"
      CACHE_DIR="${cacheDir}"
      HASH_FILE="$PROFILE_DIR/.nix-extensions-hash"
      NEW_HASH="${extensionsHash}"

      if [ -d "$PROFILE_DIR" ]; then
        OLD_HASH=""
        if [ -f "$HASH_FILE" ]; then
          OLD_HASH="$(cat "$HASH_FILE")"
        fi

        if [ "$OLD_HASH" != "$NEW_HASH" ]; then
          echo "Firefox extensions changed, clearing startup cache for $PROFILE_DIR..."
          if [ -d "$CACHE_DIR/startupCache" ]; then
            run rm -rf "$CACHE_DIR/startupCache"
          fi
          if [ -f "$PROFILE_DIR/addonStartup.json.lz4" ]; then
            run rm -f "$PROFILE_DIR/addonStartup.json.lz4"
          fi
          run sh -c 'printf "%s\n" "$1" > "$2"' _ "$NEW_HASH" "$HASH_FILE"
        fi
      fi
    '';
  };
}
