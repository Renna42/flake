{
  programs.vscodium.profiles.default.userSettings = {
    # keep-sorted start block=yes
    "database-client.telemetry.usesOnlineServices" = false;
    "diffEditor.ignoreTrimWhitespace" = false;
    "editor.acceptSuggestionOnEnter" = "smart";
    "editor.accessibilitySupport" = "off";
    "editor.bracketPairColorization.enabled" = true;
    "editor.guides.bracketPairs" = "active";
    "editor.inlineSuggest.enabled" = true;
    "editor.quickSuggestions" = {
      "strings" = "on";
    };
    "editor.smoothScrolling" = false;
    "editor.stickyScroll.enabled" = true;
    "explorer.confirmDelete" = false;
    "explorer.confirmPasteNative" = false;
    "explorer.fileNesting.patterns" = {
      "*.ts" = "\${capture}.js";
      "*.js" = "\${capture}.js.map, \${capture}.min.js, \${capture}.d.ts";
      "*.jsx" = "\${capture}.js";
      "*.tsx" = "\${capture}.ts";
      "tsconfig.json" = "tsconfig.*.json";
      "package.json" = "package-lock.json, yarn.lock, pnpm-lock.yaml, bun.lockb, bun.lock";
      "Cargo.toml" = "Cargo.lock";
      "*.sqlite" = "\${capture}.\${extname}-*";
      "*.db" = "\${capture}.\${extname}-*";
      "*.sqlite3" = "\${capture}.\${extname}-*";
      "*.db3" = "\${capture}.\${extname}-*";
      "*.sdb" = "\${capture}.\${extname}-*";
      "*.s3db" = "\${capture}.\${extname}-*";
    };
    "files.associations" = {
      "*.css" = "tailwindcss";
      "LICENSE" = "plaintext";
      "Untitled-*" = "txt";
    };
    "files.autoGuessEncoding" = true;
    "files.defaultLanguage" = "txt";
    "files.exclude" = {
      "**/.classpath" = true;
      "**/.project" = true;
      "**/.settings" = true;
      "**/.factorypath" = true;
      "**/.DS_Store" = true;
      "**/.direnv" = true;
    };
    "git.autoStash" = true;
    "git.autofetch" = true;
    "git.confirmSync" = false;
    "git.enableSmartCommit" = true;
    "git.replaceTagsWhenPull" = true;
    "redhat.telemetry.enabled" = false;
    "search.smartCase" = true;
    "security.workspace.trust.untrustedFiles" = "open";
    "shellcheck.disableVersionCheck" = true;
    "telemetry.feedback.enabled" = false;
    "telemetry.telemetryLevel" = "off";
    "terminal.integrated.initialHint" = false;
    "update.mode" = "none";
    "vscode-office.enableTelemetry" = false;
    "workbench.colorCustomizations" = {
      "terminal.background" = "#00000000";
    };
    "workbench.productIconTheme" = "fluent-icons";
    "workbench.startupEditor" = "none";
    "workbench.tree.enableStickyScroll" = true;
    # keep-sorted end
  };
}
