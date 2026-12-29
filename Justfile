set shell := ["bash", "-euo", "pipefail", "-c"]

# Default to deploying the current platform
[linux]
default: deploy

# Default to deploying the current platform
[macos]
default: darwin-deploy

# Format repository files with treefmt
fmt *FLAGS:
  treefmt {{ FLAGS }}

# Inspect flake outputs interactively
inspect:
  nix run github:bluskript/nix-inspect -- -p .

# Install NixOS on a remote host via nixos-anywhere (destructive)
install hostname target *FLAGS:
  nix run github:nix-community/nixos-anywhere -- \
    --flake .#{{ hostname }} \
    --target-host {{ target }} \
    --copy-host-keys \
    --disko-mode disko \
    {{ FLAGS }}

# Bootstrap a NixOS host directly onto a disk via disko-install (destructive)
bootstrap hostname disk:
  nix --extra-experimental-features "nix-command flakes" run 'github:nix-community/disko#disko-install' -- --flake .#{{ hostname }} --disk main {{ disk }}

# Fetch hardware-configuration.nix from a remote host
generate-hardware-config hostname target:
  ssh {{ target }} "nix --extra-experimental-features nix-command --extra-experimental-features flakes shell nixpkgs#nixos-install-tools -c nixos-generate-config --show-hardware-config --no-filesystems" > ./configurations/{{ hostname }}/hardware-configuration.nix

# Build disko disk images for a NixOS host
build-disko-image hostname:
  nix --extra-experimental-features nix-command --extra-experimental-features flakes build .#nixosConfigurations.{{ hostname }}.config.system.build.diskoImages --log-format internal-json |& nom --json

# Build current NixOS system configuration
build *FLAGS:
  nixos-rebuild build --flake .# --sudo --show-trace --log-format internal-json {{ FLAGS }} |& nom --json

# Build and switch current NixOS system configuration
deploy *FLAGS:
  nixos-rebuild switch --flake .# --sudo --show-trace --log-format internal-json {{ FLAGS }} |& nom --json

# Build current NixOS configuration for next boot
boot *FLAGS:
  nixos-rebuild boot --flake .# --sudo --show-trace --log-format internal-json {{ FLAGS }} |& nom --json

# Dry-run NixOS rebuild for current host
dryrun *FLAGS:
  nixos-rebuild dry-run --flake .# --sudo --show-trace --log-format internal-json {{ FLAGS }} |& nom --json

# Bootstrap nix-darwin on macOS
darwin-bootstrap:
  sudo nix --extra-experimental-features nix-command --extra-experimental-features flakes run nix-darwin -- switch --flake .#

# Build and switch current nix-darwin configuration
darwin-deploy *FLAGS:
  nh darwin switch .# -- --show-trace {{ FLAGS }}

# Build current nix-darwin configuration
darwin-build *FLAGS:
  nh darwin build .# -- --show-trace {{ FLAGS }}

# Wipe generations older than 7 days and run nix store GC
gc:
  sudo nix profile wipe-history --profile /nix/var/nix/profiles/system --older-than 7d
  sudo nix store gc --debug

# Update all flake inputs
update:
  nix flake update

# Scan SSH host ed25519 key and convert to age public key
scan-age-key target:
  ssh {{ target }} cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age

# Re-encrypt all sops secret files after key changes
updatekeys:
  sops updatekeys secrets/* -y

# Deploy all deploy-rs targets
rdeploy:
  deploy

# Deploy a specific host via deploy-rs
rdeploy-host hostname:
  deploy .#{{ hostname }}

# Switch a remote NixOS host directly via nixos-rebuild
rdeploy-host-bare hostname target:
  nixos-rebuild switch --flake .#{{ hostname }} --target-host {{ target }} --log-format internal-json |& nom --json

# Generate Syncthing cert/key pair and encrypt into secrets/st-<hostname>.yaml
st-generate hostname=`hostname -s`:
  #!/usr/bin/env bash
  set -euo pipefail
  export STHOMEDIR="$(mktemp -d)"
  trap 'rm -rf "$STHOMEDIR"' EXIT
  nix run nixpkgs#syncthing -- generate
  export STCERT="$(cat "${STHOMEDIR}/cert.pem")"
  export STKEY="$(cat "${STHOMEDIR}/key.pem")"
  export OUTPUT="secrets/st-{{ hostname }}.yaml"
  yq --null-input '
    .st_cert = strenv(STCERT) | .st_cert style="literal" |
    .st_key = strenv(STKEY) | .st_key style="literal"
  ' | sops -e --filename-override "${OUTPUT}" /dev/stdin > "${OUTPUT}"
