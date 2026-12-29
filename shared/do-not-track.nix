{
  config,
  lib,
  ...
}: let
  cfg = config.renna.do-not-track;
in {
  options.renna.do-not-track = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Environment variables to prevent tracking";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.variables = {
      # keep-sorted start
      ASTRO_TELEMETRY_DISABLED = "1";
      AZURE_CORE_COLLECT_TELEMETRY = "0";
      CLOUDSDK_CORE_DISABLE_USAGE_REPORTING = "true";
      DOTNET_CLI_TELEMETRY_OPTOUT = "1";
      DO_NOT_TRACK = "1";
      GATSBY_TELEMETRY_DISABLED = "1";
      GOTELEMETRY = "off";
      HOMEBREW_NO_ANALYTICS = "1";
      NEXT_TELEMETRY_DISABLED = "1";
      NUXT_TELEMETRY_DISABLED = "1";
      POWERSHELL_TELEMETRY_OPTOUT = "1";
      RTK_TELEMETRY_DISABLED = "1";
      SAM_CLI_TELEMETRY = "0";
      SCARF_ANALYTICS = "false";
      STNOUPGRADE = "1";
      STORYBOOK_DISABLE_TELEMETRY = "1";
      TURBO_TELEMETRY_DISABLED = "1";
      VCPKG_DISABLE_METRICS = "1";
      WRANGLER_SEND_METRICS = "false";
      # keep-sorted end
    };
  };
}
