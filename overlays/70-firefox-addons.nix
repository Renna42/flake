{inputs, ...}: final: prev: let
  mkFirefoxAddon = {
    pname,
    version,
    addonId,
    src,
    license,
  }:
    inputs.firefox-addons.lib.buildFirefoxAddon {
      inherit pname version addonId;
      derivationArgs = {
        inherit src;
        meta = {
          inherit license;
          addonName = pname;
          platform = final.lib.platforms.all;
        };
      };
    } {
      inherit (final) lib;
      pkgs = final;
    };
in {
  firefox-addons =
    prev.firefox-addons
    // {
      widevineproxy2 = mkFirefoxAddon rec {
        pname = "WidevineProxy2";
        version = "1.2.7";
        addonId = "DevLARLEY@larley.dev";
        src = final.fetchurl {
          url = "https://github.com/DevLARLEY/WidevineProxy2/releases/download/v${version}/WidevineProxy2-${version}.xpi";
          hash = "sha256-/24n9eRL5h2LQ1oi+TX+R9K2u4Y02pjYvaB3RTmXDhc=";
        };
        license = final.lib.licenses.gpl3Plus;
      };

      vineless = mkFirefoxAddon rec {
        pname = "Vineless";
        version = "2.1";
        addonId = "vineless@ingan121.com";
        src = final.fetchurl {
          url = "https://github.com/Ingan121/Vineless/releases/download/${version}/Vineless-${version}.xpi";
          hash = "sha256-BZ/6vv4LlTZDMSwHbcM76eOhtZqpZdgi2wXySEp7G6M=";
        };
        license = final.lib.licenses.gpl3Plus;
      };

      # only a placeholder
      sponsorskippernet = mkFirefoxAddon rec {
        pname = "sponsorskippernet-extension";
        version = "1.5.0";
        addonId = "sponsorskippernet@std-microblock.github.io";
        src = final.fetchurl {
          url = "https://github.com/std-microblock/SponsorSkipperNet/releases/download/v${version}/sponsorskippernet-firefox-${version}.xpi";
          hash = "sha256-RBSI07Jqle/6dftyCynYgQVXLhFvYSmxO1FoDbdIOOs=";
        };
        license = final.lib.licenses.mit;
      };
    };
}
