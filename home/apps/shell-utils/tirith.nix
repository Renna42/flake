{unstablePkgs, ...}: {
  programs.tirith = {
    enable = true;
    package = unstablePkgs.tirith;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    # https://github.com/sheeki03/tirith/blob/main/crates/tirith/assets/policy_templates/individual.yaml
    policy = {
      # keep-sorted start block=yes
      allow_bypass_env = true;
      allow_bypass_env_noninteractive = false;
      allowlist_rules = [
        {
          rule_id = "curl_pipe_shell";
          patterns = [
            "get.docker.com"
            "sh.rustup.rs"
          ];
        }
      ];
      env_guard_enabled = true;
      fail_mode = "open";
      hooks_guard_enabled = true;
      paranoia = 1;
      severity_overrides = {
        # keep-sorted start
        analysis_incomplete = "INFO";
        curl_pipe_shell = "MEDIUM";
        mass_file_deletion = "INFO";
        non_ascii_path = "INFO";
        pipe_to_interpreter = "MEDIUM";
        plain_http_to_sink = "MEDIUM";
        private_network_access = "INFO";
        raw_ip_url = "INFO";
        shortened_url = "HIGH";
        wget_pipe_shell = "MEDIUM";
        # keep-sorted end
      };
      strict_warn = false;
      # keep-sorted end
    };
  };
}
