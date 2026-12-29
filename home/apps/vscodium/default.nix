{
  config,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./extensions.nix
    ./languages.nix
    ./settings.nix
  ];

  programs.vscodium = {
    enable = true;
    package = pkgs.unstable.vscodium;
    mutableExtensionsDir = false;
    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;
      userSettings =
        removeAttrs
        (import "${inputs.stylix}/modules/vscode/templates/settings.nix" config.stylix.fonts)
        ["workbench.colorTheme"];
    };
  };

  stylix.targets.vscodium.enable = false;
  catppuccin.vscodium.profiles.default.enable = true;

  home.sessionVariables = {
    EDITOR = "codium -wn";
  };
}
