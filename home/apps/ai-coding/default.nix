{
  config,
  lib,
  pkgs,
  ...
}: let
  ruleFiles = builtins.attrNames (
    lib.filterAttrs
    (name: type: type == "regular" && lib.hasSuffix ".md" name)
    (builtins.readDir ./rules)
  );

  rulesContext =
    lib.concatMapStringsSep "\n\n" (
      name: builtins.readFile (./rules + "/${name}")
    )
    ruleFiles;
  jsonFormat = pkgs.formats.json {};
  yamlFormat = pkgs.formats.yaml {};

  # Based on https://github.com/sheeki03/tirith/blob/main/crates/tirith/assets/policy_templates/ai-agent-heavy.yaml
  tirithAgentConfig = pkgs.linkFarm "tirith-agent-config" [
    {
      name = "tirith/policy.yaml";
      path = yamlFormat.generate "tirith-agent-policy.yaml" {
        # keep-sorted start block=yes
        allow_bypass_env = false;
        allow_bypass_env_noninteractive = false;
        allowlist = [];
        custom_rules = [
          {
            id = "no_decrypted_files";
            pattern = ''(^|[\s/'"=])\.decrypted'';
            context = ["exec"];
            severity = "critical";
            title = "Accessing .decrypted* file";
            description = "Reading or referencing .decrypted* files is forbidden.";
          }
        ];
        env_guard_enabled = true;
        escalation = [
          {
            trigger = "repeat_count";
            rule_ids = [
              "curl_pipe_shell"
              "wget_pipe_shell"
              "httpie_pipe_shell"
              "xh_pipe_shell"
              "pipe_to_interpreter"
              "pip_url_install"
              "npm_url_install"
              "package_script_dangerous"
              "package_policy_unknown_package_with_install_scripts"
              "git_typosquat"
              "threat_package_typosquat"
              "package_policy_typosquat_distance"
              "package_dependency_confusion"
              "credential_file_sweep"
              "sensitive_env_export"
              "data_exfiltration"
              "high_entropy_secret"
              "private_key_exposed"
              "credential_in_text"
              "docker_untrusted_registry"
              "base64_decode_execute"
            ];
            threshold = 5;
            window_minutes = 60;
            action = "block";
          }
          {
            trigger = "multi_medium";
            min_findings = 3;
            action = "block";
          }
        ];
        exec_guard_enabled = true;
        fail_mode = "open";
        hooks_guard_enabled = true;
        package_policy = {
          # keep-sorted start
          block_aggregate_score = 76;
          block_dependency_confusion = true;
          block_install_scripts_for_unknown_packages = true;
          block_newer_than_days = 7;
          block_not_found = true;
          block_osv_min_cvss = 7.0;
          block_typosquat_distance = 2;
          warn_aggregate_score = 51;
          warn_install_script_network_call = true;
          warn_low_downloads_below = 1000;
          warn_newer_than_days = 30;
          # keep-sorted end
        };
        paranoia = 3;
        severity_overrides = {
          # keep-sorted start
          analysis_incomplete = "INFO";
          curl_pipe_shell = "CRITICAL";
          docker_untrusted_registry = "HIGH";
          httpie_pipe_shell = "CRITICAL";
          pipe_to_interpreter = "HIGH";
          shortened_url = "HIGH";
          wget_pipe_shell = "CRITICAL";
          xh_pipe_shell = "CRITICAL";
          # keep-sorted end
        };
        strict_warn = false;
        # keep-sorted end
      };
    }
  ];

  # Uses --no-daemon with a dedicated XDG_CONFIG_HOME so agent commands are
  # evaluated against the stricter policy without sharing the interactive daemon.
  tirithPreToolHook = pkgs.writeShellScript "agy-tirith-pre-tool-hook" ''
    jq=${lib.getExe pkgs.jq}
    tirith=${lib.getExe config.programs.tirith.package}

    cmd="$("$jq" -r '.toolCall.args.CommandLine // ""')"
    [ -z "$cmd" ] && printf '{}\n' && exit 0

    result="$(XDG_CONFIG_HOME="${tirithAgentConfig}" "$tirith" check --non-interactive --no-daemon --format json -- "$cmd" 2>/dev/null || true)"
    action="$("$jq" -r '.action // "allow"' <<<"$result" 2>/dev/null || echo "allow")"
    requires_approval="$("$jq" -r '.requires_approval // false' <<<"$result" 2>/dev/null || echo "false")"

    if [ "$action" != "block" ] && [ "$requires_approval" = "true" ]; then
      action="warn"
    fi

    case "$action" in
      block|warn)
        decision="ask"
        [ "$action" = "block" ] && decision="deny"
        reason="$("$jq" -r '[.findings[]? | "[\(.severity)] \(.title): \(.description)"] | join("; ")' <<<"$result" 2>/dev/null || true)"
        "$jq" -nc --arg decision "$decision" --arg reason "tirith ($action): ''${reason:-policy matched}" \
          '{decision: $decision, reason: $reason}'
        ;;
      *)
        printf '{}\n'
        ;;
    esac
  '';

  sensitiveFilesPreToolHook = pkgs.writeShellScript "agy-sensitive-files-pre-tool-hook" ''
    jq=${lib.getExe pkgs.jq}

    path="$("$jq" -r '.toolCall.args.Path // ""')"
    [ -z "$path" ] && printf '{}\n' && exit 0

    base="''${path##*/}"
    case "$base" in
      .decrypted* | .env | .env.* | .ENV | .ENV.* | *.tfstate | *.tfstate.* | *.tfvars)
        "$jq" -nc --arg p "$base" '{decision: "deny", reason: ("Access to sensitive file is blocked: " + $p)}'
        exit 0
        ;;
    esac

    case "$path" in
      */.terraform | */.terraform/*)
        "$jq" -nc --arg p "$path" '{decision: "deny", reason: ("Access to sensitive path is blocked: " + $p)}'
        exit 0
        ;;
    esac

    printf '{}\n'
  '';

  sensitivePaths = [
    ".env"
    ".env.bak"
    ".ENV"
    ".venv"
    ".venv.bak"
    ".terraform"
    "${config.home.homeDirectory}/flake/secrets"
    "${config.home.homeDirectory}/.ssh"
    "${config.home.homeDirectory}/.gnupg"
    "${config.home.homeDirectory}/.config/sops"
  ];

  sharedUserSettings = {
    # keep-sorted start
    autoExecutionPolicy = "CASCADE_COMMANDS_AUTO_EXECUTION_EAGER";
    browserJsExecutionPolicy = "BROWSER_JS_EXECUTION_POLICY_AUTO";
    nonWorkspaceFileAccessPolicy = "AGENT_SETTING_POLICY_ALLOW";
    permissionPreset = "AGENT_PERMISSION_PRESET_AUTO";
    queuedMessageDeliveryStrategy = "MESSAGE_DELIVERY_STRATEGY_NEXT_INVOCATION";
    # keep-sorted end
  };

  antigravityPlugins = {
    # keep-sorted start
    android-cli-plugin = "antigravity-plugins-official";
    github = "antigravity-plugins-official";
    modern-web-guidance-plugin = "antigravity-plugins-official";
    obsidian = "antigravity-plugins-partners";
    # keep-sorted end
  };
in {
  sops.secrets.mcp_context7_api_key = {};

  home.packages = [
    pkgs.llm-agents.rtk
    pkgs.renna.agy-hud
  ];

  programs.mcp = {
    enable = true;
    servers = {
      # keep-sorted start block=yes
      context7 = {
        command = toString (pkgs.writeShellScript "mcp-context7" ''
          export CONTEXT7_API_KEY="$(cat ${config.sops.secrets.mcp_context7_api_key.path})"
          exec ${lib.getExe' pkgs.nodejs "npx"} -y @upstash/context7-mcp@latest
        '');
      };
      deepwiki = {
        url = "https://mcp.deepwiki.com/mcp";
      };
      fetch = {
        command = lib.getExe' pkgs.uv "uvx";
        args = ["mcp-server-fetch"];
      };
      grep-app = {
        transportType = "streamable-http";
        url = "https://mcp.grep.app";
      };
      mdn = {
        transportType = "streamable-http";
        url = "https://mcp.mdn.mozilla.net/";
        headers = {
          "X-Moz-1st-Party-Data-Opt-Out" = "1";
        };
      };
      nixos = {
        command = lib.getExe' pkgs.uv "uvx";
        args = [
          "--with=mcp<2"
          "mcp-nixos"
        ];
      };
      weather = {
        command = lib.getExe' pkgs.nodejs "npx";
        args = [
          "-y"
          "@dangahagan/weather-mcp@latest"
        ];
        env = {
          ENABLED_TOOLS = "full";
        };
      };
      # keep-sorted end
    };
  };

  programs.antigravity-cli = {
    enable = true;
    package = pkgs.llm-agents.antigravity-cli;
    enableMcpIntegration = true;
    mutableSettings = true;
    settings = {
      # keep-sorted start block=yes
      agentMode = "accept-edits";
      agentViewOnStart = true;
      allowNonWorkspaceAccess = true;
      altScreenMode = "always";
      artifactReviewPolicy = "agent-decides";
      effort = "low";
      historySize = -1;
      notifications = true;
      orchestrator = {
        executor = "gemini-helium-high";
        planner = "gemini-4-neon-high";
      };
      pickerGrouping = "grouped";
      queuedMessages = "send-immediately";
      runningLightSpeed = "fast";
      sharedServer = "auto-start";
      showFeedbackSurvey = false;
      showThinking = true;
      showTips = false;
      statusLine = {
        command = "${lib.getExe pkgs.renna.agy-hud} statusline";
        type = "command";
      };
      toolPermission = "always-proceed";
      trustedWorkspaces = [
        "${config.home.homeDirectory}/flake"
      ];
      usageIndicators = [
        "context"
        "quota"
        "reset"
      ];
      useTerminalCursor = true;
      userSettings = sharedUserSettings;
      # keep-sorted end
    };

    permissions = {
      allow = [
        "command(grep)"
        "command(echo)"
        "command(git branch)"
        "command(git show)"
        "command(git log)"
        "command(rtk git branch)"
        "command(rtk git show)"
        "command(rtk git log)"
        "command(gh issue view)"
        "command(gh pr view)"
        "command(gh pr diff)"
        "command(gh label list)"
      ];

      deny =
        [
          "command(rm -rf)"
          "command(rm -fr)"
          "command(sudo)"

          "command(git push --force)"
          "command(git push -f)"
          "command(git reset --hard)"
          "command(git clean -fd)"

          "command(rtk git push --force)"
          "command(rtk git push -f)"
          "command(rtk git reset --hard)"
          "command(rtk git clean -fd)"
        ]
        ++ lib.concatMap (path: ["read_file(${path})" "write_file(${path})"]) sensitivePaths;

      ask = [
        "command(git push)"
        "command(rtk git push)"

        "command(nixos-rebuild switch)"
        "command(nixos-rebuild boot)"
        "command(nixos-rebuild test)"
        "command(darwin-rebuild switch)"
        "command(home-manager switch)"

        "command(nh os switch)"
        "command(nh os boot)"
        "command(nh os test)"
        "command(nh darwin switch)"
        "command(nh home switch)"
        "command(nh clean)"

        "command(deploy)"
      ];
    };

    context = {
      GEMINI = rulesContext;
    };
  };

  home.file.".gemini/config/hooks.json".source = jsonFormat.generate "antigravity-hooks.json" (
    {
      sensitive-files-guard = {
        PreToolUse = [
          {
            matcher = "read_file|write_file|edit_file";
            hooks = [
              {
                type = "command";
                command = "${sensitiveFilesPreToolHook}";
                timeout = 5;
              }
            ];
          }
        ];
      };
    }
    // lib.optionalAttrs config.programs.tirith.enable {
      tirith-guard = {
        PreToolUse = [
          {
            matcher = "run_command";
            hooks = [
              {
                type = "command";
                command = "${tirithPreToolHook}";
                timeout = 10;
              }
            ];
          }
        ];
      };
    }
  );

  home.activation = {
    antigravityPlugins = lib.hm.dag.entryAfter ["writeBoundary"] (
      lib.concatStringsSep "\n" (
        lib.mapAttrsToList (name: marketplace: ''
          if [ ! -d "$HOME/.gemini/config/plugins/${name}" ]; then
            run ${lib.getExe pkgs.llm-agents.antigravity-cli} plugin install "${name}@${marketplace}"
          fi
        '')
        antigravityPlugins
      )
    );

    antigravitySharedConfig = lib.hm.dag.entryAfter ["linkGeneration"] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.home.homeDirectory}/.gemini/config/config.json";
        staticSettings = jsonFormat.generate "antigravity-shared-config.json" {
          userSettings = sharedUserSettings;
        };
        mode = "600";
      }
    );

    rtkHook = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [ ! -d "$HOME/.gemini/config/plugins/rtk" ]; then
        run ${lib.getExe pkgs.llm-agents.rtk} init --global --agent antigravity
      fi
    '';
  };
}
