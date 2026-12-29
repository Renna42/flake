_: {
  programs.firefox.policies = {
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
  };
}
