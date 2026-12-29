{pkgs, ...}: {
  home.packages = with pkgs; [
    # keep-sorted start
    alejandra
    flat-flake
    nixd
    nixfmt-rs
    nixfmt-tree
    nvfetcher
    # keep-sorted end
  ];
}
