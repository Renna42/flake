{
  lib,
  pkgs,
  ...
}: {
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
    lfs.enable = true;
    signing = {
      key = ''
        ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGB2uuw6/tQo99cUQWzgwqP0KdPagwceBBgOYTVejhyI Renna Zhou
      '';
      format = "ssh";
      signByDefault = true;
    };
    ignores = [
      # https://www.toptal.com/developers/gitignore/api/linux,macos,windows
      # Linux
      "*~"
      # temporary files which can be created if a process still has a handle open of a deleted file
      ".fuse_hidden*"
      # KDE directory preferences
      ".directory"
      # Linux trash folder which might appear on any partition or disk
      ".Trash-*"
      # .nfs files are created when an open file is removed but is still being accessed
      ".nfs*"

      # macOS
      ".DS_Store"
      ".AppleDouble"
      ".LSOverride"
      # Icon must end with two \r
      "Icon\r\r"
      # Thumbnails
      "._*"
      # Files that might appear in the root of a volume
      ".DocumentRevisions-V100"
      ".fseventsd"
      ".Spotlight-V100"
      ".TemporaryItems"
      ".Trashes"
      ".VolumeIcon.icns"
      ".com.apple.timemachine.donotpresent"
      # Directories potentially created on remote AFP share
      ".AppleDB"
      ".AppleDesktop"
      "Network Trash Folder"
      "Temporary Items"
      ".apdisk"
      # iCloud generated files
      "*.icloud"

      # Windows
      # Windows thumbnail cache files
      "Thumbs.db"
      "Thumbs.db:encryptable"
      "ehthumbs.db"
      "ehthumbs_vista.db"
      # Dump file
      "*.stackdump"
      # Folder config file
      "[Dd]esktop.ini"
      # Recycle Bin used on file shares
      "$RECYCLE.BIN/"
      # Windows Installer files
      "*.cab"
      "*.msi"
      "*.msix"
      "*.msm"
      "*.msp"
      # Windows shortcuts
      "*.lnk"
    ];
    settings = let
      email = "is@renna.dev";
    in {
      user = {
        inherit email;
        name = "Renna Z.";
      };
      sendemail = {
        sendmailCmd = "git-msgraph";
        from = email;
      };
      credential.helper = lib.optionalString pkgs.stdenv.hostPlatform.isLinux "libsecret";
      core.autocrlf = "input";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      alias.ignore = "!gi() { curl -sL https://www.toptal.com/developers/gitignore/api/$@ ;}; gi";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      light = false;
      hyperlinks = true;
      hyperlinks-file-link-format = "vscode://file/{path}:{line}";
      true-color = "always";
      side-by-side = true;
      line-numbers = true;
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings = {
      git_protocol = "https";
    };
  };
}
