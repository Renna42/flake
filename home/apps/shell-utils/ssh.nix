_: {
  home.sessionVariables = {
    # VSCodium required this to sign commits
    SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # https://github.com/k4yt3x/ssh_config
    settings = {
      "*" = {
        KexAlgorithms = [
          "mlkem768x25519-sha256"
          "sntrup761x25519-sha512"
          "sntrup761x25519-sha512@openssh.com"
        ];
        Ciphers = [
          "aes256-gcm@openssh.com"
          "aes128-gcm@openssh.com"
        ];
        MACs = [
          "hmac-sha2-512-etm@openssh.com"
          "hmac-sha2-256-etm@openssh.com"
          "umac-128-etm@openssh.com"
        ];
        Compression = false;

        HostKeyAlgorithms = [
          "ssh-mldsa44-ed25519-cert"
          "ssh-ed25519-cert-v01@openssh.com"
          "sk-ssh-ed25519-cert-v01@openssh.com"
          "rsa-sha2-512-cert-v01@openssh.com"
          "rsa-sha2-256-cert-v01@openssh.com"
          "ssh-mldsa44-ed25519"
          "ssh-ed25519"
          "sk-ssh-ed25519@openssh.com"
          "rsa-sha2-512"
          "rsa-sha2-256"
        ];
        RequiredRSASize = 3072;
        StrictHostKeyChecking = "ask";
        CheckHostIP = true;
        HashKnownHosts = true;
        VisualHostKey = true;

        PreferredAuthentications = "publickey,password";
        PubkeyAuthentication = true;
        PasswordAuthentication = true;
        KbdInteractiveAuthentication = false;

        ForwardAgent = false;
        ForwardX11 = false;
        ForwardX11Trusted = false;
        ServerAliveInterval = 60;
      };
      "github.com" = {
        ForwardAgent = true;
      };
      "git.dn42.dev" = {
        ForwardAgent = true;
      };
      "git.asnk.io" = {
        ForwardAgent = true;
      };
      "10.22.0.1" = {
        KexAlgorithms = "+curve25519-sha256";
        Ciphers = "+chacha20-poly1305@openssh.com";
        HostKeyAlgorithms = "+rsa-sha2-256";
        RequiredRSASize = 2048;
      };
    };
  };
}
