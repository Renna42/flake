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
      deny = [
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

        "read_file(.env)"
        "read_file(${config.home.homeDirectory}/.ssh)"
        "read_file(${config.home.homeDirectory}/.config/sops)"
      ];

      ask = [
        "command(git push)"
        "command(rtk git push)"
        "command(darwin-rebuild)"
        "command(nixos-rebuild)"
        "command(home-manager switch)"
      ];
    };

    context = {
      GEMINI = rulesContext;
    };
  };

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
