{
  inputs,
  unstablePkgs,
  ...
}: let
  inherit (unstablePkgs) qq;
in {
  imports = [
    inputs.linuxqq-wayland-fix.homeModules.default
  ];

  programs.linuxqq-wayland-fix = {
    inherit qq;
    enable = true;
  };
}
