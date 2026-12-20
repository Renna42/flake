{
  unstablePkgs,
  osConfig,
  ...
}: {
  home.packages = with unstablePkgs; [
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
    defaultWinePackage = unstablePkgs.dwproton-bin;
    protonPackages = [
      unstablePkgs.dwproton-bin
    ];
    extraPackages = with unstablePkgs; [
      mangohud
    ];
  };
  # Lutris runtime has some incompatible libraries
  home.sessionVariables.LUTRIS_RUNTIME = "0";
}
