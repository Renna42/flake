{
  config,
  lib,
  pkgs,
  ...
}: let
  myKernelPackageFor = kernel: let
    # ccacheCC = pkgs.ccacheWrapper.override {
    #   inherit (kernel.stdenv) cc;
    #   extraConfig = let
    #     cfg = config.programs.ccache;
    #   in ''
    #     export CCACHE_COMPRESS=1
    #     export CCACHE_DIR="${config.programs.ccache.cacheDir}"
    #     export CCACHE_UMASK=000
    #     export CCACHE_SLOPPINESS=random_seed,include_file_mtime,time_macros
    #     if [ ! -d "$CCACHE_DIR" ]; then
    #       echo "====="
    #       echo "Directory '$CCACHE_DIR' does not exist"
    #       echo "Please create it with:"
    #       echo "  sudo mkdir -m0777 '$CCACHE_DIR'"
    #       echo "  sudo chown ${cfg.owner}:${cfg.group} '$CCACHE_DIR'"
    #       echo "====="
    #       exit 1
    #     fi
    #     if [ ! -w "$CCACHE_DIR" ]; then
    #       echo "====="
    #       echo "Directory '$CCACHE_DIR' is not accessible for user $(whoami)"
    #       echo "Please verify its access permissions"
    #       echo "====="
    #       exit 1
    #     fi
    #   '';
    # };
    # ccBin =
    #   if (ccacheCC.isClang or false)
    #   then "clang"
    #   else "cc";
    # cxxBin =
    #   if (ccacheCC.isClang or false)
    #   then "clang++"
    #   else "c++";
    # ccacheMakeFlags = [
    #   "CC=${lib.getExe' ccacheCC ccBin}"
    #   "HOSTCC=${lib.getExe' ccacheCC ccBin}"
    #   "HOSTCXX=${lib.getExe' ccacheCC cxxBin}"
    # ];
    # ccacheKernelStdenv = let
    #   newStdenv = pkgs.overrideCC kernel.stdenv ccacheCC;
    #   mkCCachePlatform = platform:
    #     platform
    #     // {
    #       linux-kernel =
    #         platform.linux-kernel
    #         // {
    #           makeFlags =
    #             (platform.linux-kernel.makeFlags or [])
    #             ++ ccacheMakeFlags;
    #         };
    #     };
    # in
    #   newStdenv.override {
    #     hostPlatform = mkCCachePlatform newStdenv.hostPlatform;
    #     buildPlatform = mkCCachePlatform newStdenv.buildPlatform;
    #   };
    # ccacheKernel =
    #   (kernel.override {
    #     stdenv = ccacheKernelStdenv;
    #     buildPackages =
    #       pkgs.buildPackages
    #       // {
    #         stdenv = ccacheKernelStdenv;
    #       };
    #   }).overrideAttrs (old: {
    #     makeFlags = (old.makeFlags or []) ++ ccacheMakeFlags;
    #   });
    kernelPackages = pkgs.linuxKernel.packagesFor kernel;

    llvmOverride = kernelPackages_:
      kernelPackages_.extend (
        _final: prev:
          lib.mapAttrs (
            n: v:
              if
                builtins.elem "LLVM=1" kernelPackages_.kernel.commonMakeFlags
                && !(builtins.elem n ["kernel"])
                && lib.isDerivation v
                && ((v.overrideAttrs or null) != null)
              then
                v.overrideAttrs (old: {
                  postPatch =
                    (
                      if (old.postPatch or null) == null
                      then ""
                      else old.postPatch
                    )
                    + ''
                      if [ -f Makefile ]; then
                        substituteInPlace Makefile --replace "gcc" "cc"
                      fi
                    '';
                })
              else v
          )
          prev
      );

    nvidiaOverride = let
      patch = p: let
        patched = p.overrideAttrs (old: {
          buildInputs = (old.buildInputs or []) ++ (with pkgs; [llvmPackages.libunwind]);

          # Somehow fixup phase is ran twice
          postFixup =
            (old.postFixup or "")
            + ''
              # Skip patching if latest patch is not available
              SED_ENCODE=$(cat "${pkgs.sources.nvidia-patch.src}/patch.sh" \
                | grep '"${old.version}"' \
                | head -n1 \
                | cut -d"'" -f2 \
                || echo "")
              SED_FBC=$(cat "${pkgs.sources.nvidia-patch.src}/patch-fbc.sh" \
                | grep '"${old.version}"' \
                | head -n1 \
                | cut -d"'" -f2 \
                || echo "")

              if [ -f "$out/lib/libnvidia-encode.so.${old.version}" ]; then
                echo "Patch $out/lib/libnvidia-encode.so.${old.version}"
                sed -i "$SED_ENCODE" "$out/lib/libnvidia-encode.so.${old.version}"
                LANG=C grep -obUaP "$(echo "$SED_ENCODE" | cut -d'/' -f3)" "$out/lib/libnvidia-encode.so.${old.version}"
              fi

              if [ -f "$out/lib/libnvidia-fbc.so.${old.version}" ]; then
                echo "Patch $out/lib/libnvidia-fbc.so.${old.version}"
                sed -i "$SED_FBC" "$out/lib/libnvidia-fbc.so.${old.version}"
                LANG=C grep -obUaP "$(echo "$SED_FBC" | cut -d'/' -f3)" "$out/lib/libnvidia-fbc.so.${old.version}"
              fi
            '';
        });
      in
        patched.overrideAttrs (old: {
          passthru =
            old.passthru
            // {
              settings = old.passthru.settings.overrideAttrs (old: {
                buildInputs = (old.buildInputs or []) ++ (with pkgs; [llvmPackages.libunwind]);
              });
              persistenced = old.passthru.persistenced.overrideAttrs (old: {
                buildInputs = (old.buildInputs or []) ++ (with pkgs; [llvmPackages.libunwind]);
              });
            };
        });
    in
      kernelPackages_:
        kernelPackages_.extend (
          final: prev:
            (lib.mapAttrs (
                n: v:
                  if lib.hasPrefix "nvidia_x11" n && lib.isDerivation v
                  then patch v
                  else v
              )
              prev)
            // {
              nvidiaPackages =
                lib.mapAttrs (
                  _n: v:
                    if lib.isDerivation v
                    then patch v
                    else v
                )
                prev.nvidiaPackages;
            }
        );
  in
    lib.foldr (a: a)
    kernelPackages
    [
      llvmOverride
      nvidiaOverride
    ];

  isCachyOS = lib.hasInfix "cachyos" (config.renna.kernel.pname or "");
in {
  options = {
    renna.kernel = lib.mkOption {
      type = lib.types.attrs;
      default =
        if pkgs.stdenv.hostPlatform.isx86_64
        then pkgs.cachyosKernels.linux-cachyos-latest-lto
        else pkgs.linux;
    };
  };

  config = {
    boot = {
      initrd = {
        compressor = "zstd";
        compressorArgs = [
          "-19"
          "-T0"
        ];
        systemd.emergencyAccess = "$y$j9T$KHYs8lBhE5S.gupM7N/QE/$zurxi/XMT5n6aACZu9tz3RBLBQ6Ge/eCUwODOjRMqe0";
      };
      kernelPackages = myKernelPackageFor config.renna.kernel;
      kernelParams =
        [
          "cgroup_enable=memory"
          "ibt=off"
          "log_buf_len=1048576"
          "nvme_core.default_ps_max_latency_us=2147483647"
          "rcuupdate.rcu_cpu_stall_suppress=1"
          "split_lock_detect=off"
          "swapaccount=1"
        ]
        ++ (lib.optionals (!config.networking.usePredictableInterfaceNames) ["net.ifnames=0"]);

      kernelModules = lib.optionals isCachyOS ["ntsync"];

      kernel.sysctl = {
        # https://wiki.archlinux.org/title/Security#Kernel_hardening
        "kernel.dmesg_restrict" = 1;
        "kernel.kptr_restrict" = 1;
        "net.core.bpf_jit_harden" = 1;
        "kernel.unprivileged_bpf_disabled" = 1;
        "kernel.yama.ptrace_scope" = 1;
        "kernel.kexec_load_disabled" = 1;

        "kernel.nmi_watchdog" = 0;

        # https://askubuntu.com/a/402940/1038244
        "vm.oom_kill_allocating_task" = 1;

        # https://github.com/NixOS/nixpkgs/pull/268121/files
        "vm.watermark_boost_factor" = 0;
        "vm.watermark_scale_factor" = 125;
        "vm.page-cluster" =
          if config.swapDevices != []
          then 3 # Kernel default
          else if config.zramSwap.enable && config.zramSwap.algorithm == "zstd"
          then 0
          else 1;

        # Increase netdev receive queue
        # May help prevent losing packets
        "net.core.netdev_max_backlog" = 4096;

        # Set size of file handles and inode cache
        "fs.file-max" = 2097152;
      };
      bcache.enable = false;
      swraid.enable = false;
      supportedFilesystems = [
        "btrfs"
        "ext4"
        "exfat"
        "fat32"
        "xfs"
      ];

      # Blacklist kernel modules vulnerable to Dirty Frag (CVE-2025-XXXX)
      # https://github.com/V4bel/dirtyfrag
      # Using extraModprobeConfig instead of blacklistedKernelModules to also
      # override the install command, preventing accidental/manual loading.
      extraModprobeConfig =
        ''
          blacklist esp4
          install esp4 ${lib.getExe' pkgs.coreutils "true"}
          blacklist esp6
          install esp6 ${lib.getExe' pkgs.coreutils "true"}
          blacklist rxrpc
          install rxrpc ${lib.getExe' pkgs.coreutils "true"}
          blacklist rds
          install rds ${lib.getExe' pkgs.coreutils "true"}
          blacklist rds_tcp
          install rds_tcp ${lib.getExe' pkgs.coreutils "true"}
        ''
        # Disable algif_aead kernel module due to the "Copy-on-Write on Demand" vulnerability:
        # https://copy.fail/
        + lib.optionalString (!config.networking.networkmanager.enable) ''
          blacklist algif_aead
          install algif_aead ${lib.getExe' pkgs.coreutils "true"}
        '';
    };

    services.udev.packages = [
      (pkgs.writeTextFile {
        name = "ntsync-udev-rules";
        text = ''KERNEL=="ntsync", MODE="0660", TAG+="uaccess"'';
        destination = "/etc/udev/rules.d/70-ntsync.rules";
      })
    ];

    hardware.block = {
      defaultScheduler =
        if isCachyOS
        then "adios"
        else "mq-deadline";
      defaultSchedulerRotational = "bfq";
      scheduler."nvme[0-9]*" =
        if isCachyOS
        then "adios"
        else "none";
    };
  };
}
