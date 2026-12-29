{
  secretsPath,
  config,
  lib,
  pkgs,
  ...
}: let
  idaPkg = pkgs.renna.ida-pro;
  idaPython = idaPkg.python;
in {
  imports = [
    ./lumen.nix
  ];

  sops.secrets."idapro.hexlic" = {
    format = "json";
    sopsFile = "${secretsPath}/idapro.hexlic";
    key = "";
    path = "${config.home.homeDirectory}/.idapro/idapro.hexlic";
  };

  programs.mcp.servers.ida = {
    command = lib.getExe' pkgs.uv "uvx";
    args = [
      "--exclude-newer=1s"
      "ida-mcp"
      "stdio"
      "--agent=antigravity"
    ];
    env = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      IDADIR = "${idaPkg}/opt/ida-pro-${idaPkg.version}";
    };
  };

  home = {
    # Only Linux has x86_64 platform
    packages = lib.optionals pkgs.stdenv.hostPlatform.isx86_64 (with pkgs; [
      renna.ida-pro
    ]);

    file =
      {
        ".idapro/themes/catppuccin-${config.catppuccin.flavor}" = {
          source =
            pkgs.fetchFromGitHub {
              owner = "catppuccin";
              repo = "ida-debugger";
              rev = "22f43b265c03f4b77fe6bcd9b09dcc3705e3092d";
              hash = "sha256-aFTEgZ8eWlOOqoQsiQ5d/eqbkMGSjb5ImZPlFhlh/2g=";
              sparseCheckout = [
                "catppuccin-${config.catppuccin.flavor}"
              ];
            }
            + "/catppuccin-${config.catppuccin.flavor}";
          recursive = true;
        };
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        ".idapro/libpython${idaPython.pythonVersion}.dylib".source = "${idaPython}/lib/libpython${idaPython.pythonVersion}.dylib";
        ".idapro/idapythonrc.py".text = ''
          import sys
          site_packages = "${idaPython}/${idaPython.sitePackages}"
          if site_packages not in sys.path:
              sys.path.insert(0, site_packages)
        '';
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        ".idapro/libpython${idaPython.pythonVersion}.so".source = "${idaPython}/lib/libpython${idaPython.pythonVersion}.so";
      };

    activation.idaPySwitch = lib.hm.dag.entryAfter ["writeBoundary"] (
      if pkgs.stdenv.hostPlatform.isLinux
      then ''
        IDAPYSWITCH="${idaPkg}/bin/idapyswitch"
        TARGET_LIB="${config.home.homeDirectory}/.idapro/libpython${idaPython.pythonVersion}.so"

        if [ -x "$IDAPYSWITCH" ] && [ -e "$TARGET_LIB" ]; then
          run "$IDAPYSWITCH" --force-path "$TARGET_LIB"
        fi
      ''
      else ''
        TARGET_LIB="${config.home.homeDirectory}/.idapro/libpython${idaPython.pythonVersion}.dylib"

        for IDAPYSWITCH in /Applications/IDA*.app/Contents/MacOS/idapyswitch; do
          if [ -x "$IDAPYSWITCH" ] && [ -e "$TARGET_LIB" ]; then
            run "$IDAPYSWITCH" --force-path "$TARGET_LIB"
          fi
        done
      ''
    );
  };
}
