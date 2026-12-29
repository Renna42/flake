{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv) hostPlatform;
  profileName = "renna";
  profilePath = config.programs.firefox.profiles.${profileName}.path;

  rawConfigPath = config.programs.firefox.configPath;
  firefoxConfigDir =
    if lib.hasPrefix "/" rawConfigPath
    then rawConfigPath
    else "${config.home.homeDirectory}/${rawConfigPath}";

  profileDir =
    if hostPlatform.isDarwin
    then "${firefoxConfigDir}/Profiles/${profilePath}"
    else "${firefoxConfigDir}/${profilePath}";

  cacheDir =
    if hostPlatform.isDarwin
    then "${config.home.homeDirectory}/Library/Caches/Firefox/Profiles/${profilePath}"
    else "${config.xdg.cacheHome}/mozilla/firefox/${profilePath}";

  extensionsHash = builtins.hashString "sha256" (
    lib.concatMapStringsSep "\n" toString
    (config.programs.firefox.profiles.${profileName}.extensions.packages or [])
  );
in {
  programs.firefox = {
    policies.ExtensionSettings = {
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

    profiles.${profileName}.extensions = {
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
  };

  home.activation.firefoxClearAddonCache = lib.hm.dag.entryAfter ["writeBoundary"] ''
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
}
