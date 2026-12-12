{pkgs, ...}: {
  home.packages = with pkgs; [
    # keep-sorted start
    _7zz
    brotli
    cpio
    lz4
    rar
    unzipNLS
    wimlib
    zstd
    # keep-sorted end
  ];
}
