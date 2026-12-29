{
  config,
  lib,
  pkgs,
  hostname,
  ...
}: let
  flake = "(builtins.getFlake \"${config.home.homeDirectory}/flake\")";
  osConfigurations =
    if pkgs.stdenv.hostPlatform.isDarwin
    then "darwinConfigurations"
    else "nixosConfigurations";
  currentHost = "${flake}.${osConfigurations}.${hostname}";
  firstHostOf = attr: "(builtins.head (builtins.attrValues ${flake}.${attr}))";
in {
  programs.vscodium.profiles.default.userSettings = {
    # keep-sorted start block=yes
    "[astro]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[bats]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[css]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[dockercompose]" = {
      "editor.insertSpaces" = true;
      "editor.tabSize" = 2;
      "editor.autoIndent" = "advanced";
      "editor.quickSuggestions" = {
        "other" = true;
        "comments" = false;
        "strings" = true;
      };
      "editor.defaultFormatter" = "redhat.vscode-yaml";
    };
    "[dockerfile]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[github-actions-workflow]" = {
      "editor.defaultFormatter" = "redhat.vscode-yaml";
    };
    "[hosts]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[html]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[ignore]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[javascript]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[javascriptreact]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[json]" = {
      "editor.defaultFormatter" = "vscode.json-language-features";
    };
    "[jsonc]" = {
      "editor.defaultFormatter" = "vscode.json-language-features";
    };
    "[jvmoptions]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[markdown]" = {
      "editor.defaultFormatter" = "yzhang.markdown-all-in-one";
    };
    "[properties]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[python]" = {
      "editor.defaultFormatter" = "charliermarsh.ruff";
      "editor.tabSize" = 4;
    };
    "[scss]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[shellscript]" = {
      "editor.defaultFormatter" = "foxundermoon.shell-format";
    };
    "[svelte]" = {
      "editor.defaultFormatter" = "svelte.svelte-vscode";
    };
    "[tailwindcss]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[typescript]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[typescriptreact]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[vue]" = {
      "editor.defaultFormatter" = "esbenp.prettier-vscode";
    };
    "[xml]" = {
      "editor.defaultFormatter" = "redhat.vscode-xml";
    };
    "[yaml]" = {
      "editor.defaultFormatter" = "redhat.vscode-yaml";
    };
    "debug.javascript.autoAttachFilter" = "disabled";
    "docker.extension.enableComposeLanguageServer" = true;
    "docker.lsp.telemetry" = "off";
    "gopls" = {
      "ui.semanticTokens" = true;
    };
    "javascript.suggest.paths" = false;
    "json.schemaDownload.trustedDomains" = {
      "https://schemastore.azurewebsites.net/" = true;
      "https://raw.githubusercontent.com/microsoft/vscode/" = true;
      "https://raw.githubusercontent.com/devcontainers/spec/" = true;
      "https://www.schemastore.org/" = true;
      "https://json.schemastore.org/" = true;
      "https://json-schema.org/" = true;
      "https://developer.microsoft.com/json-schemas/" = true;
      "https://raw.githubusercontent.com" = true;
    };
    "markdown.preview.breaks" = true;
    "markdownlint.config" = {
      MD026 = false;
    };
    "nix.enableLanguageServer" = true;
    "nix.formatterPath" = "alejandra";
    "nix.hiddenLanguageServerErrors" = [
      "textDocument/definition"
      "textDocument/codeAction"
      "textDocument/documentSymbol"
      "textDocument/inlayHint"
      "textDocument/documentLink"
    ];
    "nix.serverPath" = "nixd";
    "nix.serverSettings" = {
      "nixd" = {
        "nixpkgs" = {
          "expr" = "${currentHost}.pkgs";
        };
        "formatting" = {
          "command" = ["alejandra"];
        };
        "options" = {
          "nixos" = {
            "expr" = "${firstHostOf "nixosConfigurations"}.options";
          };
          "nix-darwin" = {
            "expr" = "${firstHostOf "darwinConfigurations"}.options";
          };
          "home-manager" = {
            "expr" = "${currentHost}.options.home-manager.users.type.getSubOptions []";
          };
          "flake-parts" = {
            "expr" = "${flake}.debug.options";
          };
          "flake-parts-per-system" = {
            "expr" = "${flake}.currentSystem.options";
          };
        };
      };
    };
    "prettier.tabWidth" = 2;
    "python.languageServer" = "None";
    "shellcheck.executablePath" = lib.getExe pkgs.shellcheck;
    "shellformat.path" = lib.getExe pkgs.shfmt;
    "svelte.enable-ts-plugin" = true;
    "typescript.locale" = "en";
    "typescript.preferences.importModuleSpecifier" = "non-relative";
    "typescript.suggest.autoImports" = true;
    "typescript.suggest.paths" = false;
    "typescript.updateImportsOnFileMove.enabled" = "always";
    # Handled by docker and github-actions extensions
    "yaml.disableSchemaDetection" = [
      "**/docker-compose.yml"
      "**/docker-compose.yaml"
      "**/docker-compose.*.yml"
      "**/docker-compose.*.yaml"
      "**/compose.yml"
      "**/compose.yaml"
      "**/compose.*.yml"
      "**/compose.*.yaml"
      "**/.github/workflows/*.yml"
      "**/.github/workflows/*.yaml"
      "**/.gitea/workflows/*.yml"
      "**/.gitea/workflows/*.yaml"
      "**/.forgejo/workflows/*.yml"
      "**/.forgejo/workflows/*.yaml"
    ];
    "yaml.schemas" = {
      "https://raw.githubusercontent.com/docker/vscode-extension/6a88caada42b57090df7ce91ec2a6561b422afe1/misc/empty.json" = [
        "compose*y*ml"
        "docker-compose*y*ml"
      ];
    };
    # keep-sorted end
  };
}
