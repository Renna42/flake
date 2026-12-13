{pkgs, ...}: {
  home.packages = with pkgs;
    [
      # keep-sorted start case=no
      bchunk
      chromaprint
      cuetools
      dovi-tool
      ffsubsync
      flac
      gpac
      hdr10plus_tool
      id3v2
      lame
      libwebp
      loudgain
      renna.ffmpeg-renna-full
      renna.harletty-bridge
      renna.ilass
      renna.justonecacophony
      renna.lapse-silero
      renna.orender
      rsgain
      shntool
      wavpack
      yt-dlp
      # keep-sorted end
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      mkvtoolnix
      n-m3u8dl-re # building dotnet packages on macOS too slow...
      picard
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      mkvtoolnix-cli # already installed a GUI version with brew
      renna.qaac
    ];
}
