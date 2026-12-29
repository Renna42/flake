{
  pkgs,
  osConfig,
  ...
}: {
  home.packages = with pkgs.unstable; [
    # keep-sorted start
    adwsteamgtk
    eden
    osu-lazer-bin
    prismlauncher
    # keep-sorted end
  ];

  programs.lutris = {
    enable = true;
    steamPackage = osConfig.programs.steam.package;
    defaultWinePackage = pkgs.unstable.dwproton-bin;
    protonPackages = [
      pkgs.unstable.dwproton-bin
    ];
    extraPackages = with pkgs.unstable; [
      mangohud
    ];
  };
  # Lutris runtime has some incompatible libraries
  home.sessionVariables.LUTRIS_RUNTIME = "0";
}
