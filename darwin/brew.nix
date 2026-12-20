_: {
  homebrew = {
    enable = true;
    enableFishIntegration = true;

    onActivation = {
      autoUpdate = false;
      # 'zap': uninstalls all formulae(and related files) not listed here.
      cleanup = "zap";
      upgrade = false;
    };

    masApps = {
      # keep-sorted start case=no
      APTV = 1630403500;
      ESTKme = 6738199509;
      Mactracker = 430255202;
      NepTunes = 1006739057;
      QQ = 451108668;
      TestFlight = 899247664;
      WeChat = 836500024;
      Xcode = 497799835;
      # keep-sorted end
      # Infuse = 1136220934; # Installing from TestFlight
    };

    taps = [
      {
        name = "Renna42/tap";
        trusted = true;
      }
      {
        name = "AnInsomniacy/rayburst";
        trusted = true;
      }
    ];
    brews = [];
    casks = [
      # keep-sorted start case=no
      "AnInsomniacy/rayburst/rayburst"
      "arch1t3cht-aegisub"
      "audacity"
      "balenaetcher"
      "bambu-studio"
      "betterdisplay"
      "bitwarden"
      "coteditor"
      "dbeaver-community"
      "discord"
      "element"
      "firefox@developer-edition"
      "font-harmonyos-sans-sc"
      "font-maple-mono-normal-nl-nf-cn"
      "font-noto-sans"
      "font-noto-sans-cjk"
      "font-noto-serif"
      "font-noto-serif-cjk"
      "font-source-han-sans-vf"
      "font-source-han-serif-vf"
      "font-symbols-only-nerd-font"
      "foobar2000"
      "freecad"
      "google-chrome"
      "gpg-suite"
      "handbrake-app"
      "iina"
      "input-source-pro"
      "jetbrains-toolbox"
      "karabiner-elements"
      "kitty"
      "launchcontrol"
      "localsend"
      "maccy"
      "mediainfo"
      "mkvtoolnix-app"
      "musicbrainz-picard"
      "obs"
      "obsidian"
      "orbstack"
      "raspberry-pi-imager"
      "Renna42/tap/angry-ip-scanner"
      "Renna42/tap/imhex"
      "Renna42/tap/makemkv"
      "Renna42/tap/orcastudio"
      "Renna42/tap/teamspeak-client@beta"
      "Renna42/tap/xld"
      "reqable"
      "shichizip-zs"
      "shottr"
      "squirrel-app"
      "steam"
      "tailscale-app"
      "tencent-meeting"
      "tinymediamanager"
      "typora"
      "uninstallpkg"
      "utm@beta"
      "wireshark-app"
      "yubico-authenticator"
      # keep-sorted end
    ];
  };
}
