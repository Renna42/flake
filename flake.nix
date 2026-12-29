{
  description = "Renna's System Flake";

  nixConfig = {
    extra-substituters = [
      # keep-sorted start
      "https://cache.lantian.pub/lantian"
      "https://cache.nixos-cuda.org"
      "https://cache.numtide.com"
      "https://catppuccin.cachix.org"
      "https://devenv.cachix.org"
      "https://linyinfeng.cachix.org"
      "https://nix-community.cachix.org"
      "https://nix-gaming.cachix.org"
      # keep-sorted end
    ];
    extra-trusted-public-keys = [
      # keep-sorted start case=no
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "linyinfeng.cachix.org-1:sPYQXcNrnCf7Vr7T0YmjXz5dMZ7aOKG3EqLja0xr9MM="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
      # keep-sorted end
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    systems.url = "github:nix-systems/default";
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };

    # keep-sorted start block=yes
    angrr = {
      url = "github:linyinfeng/angrr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    betterfox-nix = {
      url = "github:HeitorAugustoLN/betterfox-nix";
      inputs.flake-parts.follows = "flake-parts";
      inputs.import-tree.follows = "import-tree";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    bun2nix = {
      url = "github:Mic92/bun2nix";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    catppuccin = {
      url = "github:catppuccin/nix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    chinese-fonts-overlay = {
      url = "github:brsvh/chinese-fonts-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.flake-compat.follows = "flake-compat";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.utils.follows = "flake-utils";
    };
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      url = "github:petrkozorezov/firefox-addons-nix";
      inputs.flake-utils.follows = "flake-utils";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flat-flake = {
      url = "github:linyinfeng/flat-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.flake-compat.follows = "flake-compat";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gitignore-nix = {
      url = "github:hercules-ci/gitignore.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";
    linuxqq-wayland-fix = {
      url = "github:SHORiN-KiWATA/linuxqq-wayland-fix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.bun2nix.follows = "bun2nix";
      inputs.flake-parts.follows = "flake-parts";
      inputs.systems.follows = "systems";
    };
    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.flake-compat.follows = "flake-compat";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-index-database.follows = "nix-index-database";
    };
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs.flake-compat.follows = "flake-compat";
      inputs.flake-parts.follows = "flake-parts";
    };
    nix-gaming = {
      url = "github:fufexan/nix-gaming";
      inputs.flake-compat.follows = "flake-compat";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks-nix";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix4vscode = {
      url = "github:nix-community/nix4vscode";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    nixcord = {
      url = "github:kaylorben/nixcord";
      inputs.home-manager.follows = "home-manager";
      inputs.nix-darwin.follows = "darwin";
      inputs.nixpkgs-ci.follows = "nixpkgs-unstable";
      inputs.nixpkgs-packages.follows = "nixpkgs-unstable";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    nixfmt-rs = {
      url = "github:Mic92/nixfmt-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur-xddxdd = {
      url = "github:xddxdd/nur-packages";
      inputs.devshell.follows = "devshell";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nix-cachyos-kernel.follows = "nix-cachyos-kernel";
      inputs.nix-index-database.follows = "nix-index-database";
      inputs.nixfmt-rs.follows = "nixfmt-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pre-commit-hooks-nix.follows = "git-hooks-nix";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nur.follows = "nur";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # keep-sorted end
  };

  outputs = {
    self,
    nixpkgs,
    flake-parts,
    ...
  } @ inputs: let
    assetsPath = ./assets;
    secretsPath = ./secrets;

    overlays = (nixpkgs.lib.attrValues self.overlays) ++ import ./overlays {inherit inputs;};
    globalSpecialArgs = {
      inherit
        inputs
        assetsPath
        secretsPath
        overlays
        ;
    };
    nixosMachines = {
      Mizuka = {
        system = "x86_64-linux";
      };
      Quebec = {
        system = "aarch64-linux";
      };
      Shirobako = {
        system = "x86_64-linux";
      };
    };
    darwinMachines = ["Schwarzschild"];

    deployLib = inputs.deploy-rs.lib;
  in
    flake-parts.lib.mkFlake {inherit inputs;} (
      {
        withSystem,
        flake-parts-lib,
        lib,
        ...
      }: let
        inherit (flake-parts-lib) importApply;
        flakeModules = {
          renna-treefmt = importApply ./flake-modules/renna-treefmt.nix {inherit (inputs) treefmt-nix;};
          renna-git-hooks = importApply ./flake-modules/renna-git-hooks.nix {inherit (inputs) git-hooks-nix;};
        };
      in {
        imports = [
          inputs.flake-parts.flakeModules.easyOverlay
          inputs.flat-flake.flakeModules.flatFlake
          flakeModules.renna-treefmt
          flakeModules.renna-git-hooks
        ];

        flatFlake.config.allowed = [
          # keep-sorted start block=yes
          ["llm-agents" "nixpkgs"]
          ["nix-cachyos-kernel" "nixpkgs"]
          ["stylix" "base16" "fromYaml"]
          ["stylix" "base16"]
          ["stylix" "base16-fish"]
          ["stylix" "base16-helix"]
          ["stylix" "base16-vim"]
          ["stylix" "firefox-gnome-theme"]
          ["stylix" "gnome-shell"]
          ["stylix" "tinted-kitty"]
          ["stylix" "tinted-schemes"]
          ["stylix" "tinted-tmux"]
          ["stylix" "tinted-zed"]
          # keep-sorted end
        ];

        debug = true; # For nixd
        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ];
        perSystem = {
          self',
          pkgs,
          config,
          system,
          ...
        }: let
          rennaPkgs = self.lib.makePackages pkgs ./pkgs {};
        in {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system overlays;
            config = {
              allowUnfree = true;
              permittedInsecurePackages = [];
            };
          };
          _module.args.unstablePkgs = import inputs.nixpkgs-unstable {
            inherit system overlays;
            config = {
              allowUnfree = true;
              permittedInsecurePackages = [];
            };
          };

          legacyPackages = rennaPkgs;
          packages = lib.filterAttrs (_: lib.isDerivation) rennaPkgs;

          overlayAttrs = {
            renna = lib.recurseIntoAttrs self'.legacyPackages;
          };

          checks = deployLib.${system}.deployChecks self.deploy;

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              # keep-sorted start
              config.treefmt.build.wrapper
              deploy-rs
              disko
              jq
              just
              nh
              nix
              nix-output-monitor
              nixd
              nvfetcher
              openssh
              sops
              ssh-to-age
              statix
              # keep-sorted end
            ];
            inherit (config.pre-commit) shellHook;
            buildInputs = config.pre-commit.settings.enabledPackages;
            EDITOR = "codium -w";
          };
        };

        flake = {
          overlays = {
            # keep-sorted start block=yes
            chinese-fonts-overlay = inputs.chinese-fonts-overlay.overlays.default;
            firefox-addons = inputs.firefox-addons.overlays.default;
            flat-flake = inputs.flat-flake.overlays.default;
            llm-agents = final: _prev: {
              llm-agents = inputs.llm-agents.packages.${final.stdenv.hostPlatform.system};
            };
            nix-alien = inputs.nix-alien.overlays.default;
            nix-cachyos-kernel = inputs.nix-cachyos-kernel.overlays.pinned;
            nix-gaming = inputs.nix-gaming.overlays.default;
            nix4vscode = inputs.nix4vscode.overlays.default;
            nur = inputs.nur.overlays.default;
            nur-xddxdd = inputs.nur-xddxdd.overlays.inSubTree-pinnedNixpkgs;
            # keep-sorted end
          };

          lib = import ./lib {inherit (nixpkgs) lib;};

          nixosConfigurations =
            lib.mapAttrs (
              hostname: machine:
                withSystem machine.system (
                  {unstablePkgs, ...}:
                    nixpkgs.lib.nixosSystem {
                      specialArgs =
                        globalSpecialArgs
                        // {
                          inherit hostname unstablePkgs;
                        };
                      modules = [
                        ./configurations/${hostname}
                        ./nixos/common
                        ./shared
                        # keep-sorted start
                        inputs.angrr.nixosModules.angrr
                        inputs.disko.nixosModules.disko
                        inputs.home-manager.nixosModules.home-manager
                        inputs.nur-xddxdd.nixosModules.qemu-user-static-binfmt
                        inputs.sops-nix.nixosModules.sops
                        inputs.stylix.nixosModules.stylix
                        # keep-sorted end
                      ];
                    }
                )
            )
            nixosMachines;

          deploy = {
            sshUser = "root";
            user = "root";
            autoRollback = true;
            magicRollback = true;

            nodes =
              lib.mapAttrs (
                name: cfg: let
                  machine = nixosMachines.${name};
                  inherit (cfg.pkgs.stdenv.hostPlatform) system;
                  deployOverrides = removeAttrs machine ["system"];
                in
                  {
                    hostname = name;
                    profiles.system.path = deployLib.${system}.activate.nixos cfg;
                  }
                  // deployOverrides
              )
              self.nixosConfigurations;
          };

          darwinConfigurations = lib.genAttrs darwinMachines (
            hostname:
              withSystem "aarch64-darwin" (
                {unstablePkgs, ...}:
                  inputs.darwin.lib.darwinSystem {
                    specialArgs =
                      globalSpecialArgs
                      // {
                        inherit hostname unstablePkgs;
                      };
                    modules = [
                      ./darwin
                      ./shared
                      # keep-sorted start
                      inputs.angrr.darwinModules.angrr
                      inputs.home-manager.darwinModules.home-manager
                      inputs.sops-nix.darwinModules.sops
                      inputs.stylix.darwinModules.stylix
                      # keep-sorted end
                    ];
                  }
              )
          );
        };
      }
    );
}
