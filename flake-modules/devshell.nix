{
  perSystem = {
    pkgs,
    config,
    ...
  }: {
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [
        # keep-sorted start
        alejandra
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
        # keep-sorted end
      ];
      inherit (config.pre-commit) shellHook;
      buildInputs = config.pre-commit.settings.enabledPackages;
      EDITOR = "codium -w";
    };
  };
}
