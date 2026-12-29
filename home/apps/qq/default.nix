{
  inputs,
  pkgs,
  ...
}: let
  inherit (pkgs.unstable) qq;
in {
  imports = [
    inputs.linuxqq-wayland-fix.homeModules.default
  ];

  programs.linuxqq-wayland-fix = {
    inherit qq;
    enable = true;
  };
}
