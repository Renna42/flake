{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    qmk
  ];

  services.udev.packages = with pkgs; [
    via
    vial
  ];

  hardware.keyboard.qmk = {
    enable = true;
    keychronSupport = true;
  };
}
