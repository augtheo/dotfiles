{ pkgs, ... }:
{
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code;

    settings = {
      env = {
        BASH_MAX_TIMEOUT_MS = "300000";
      };
      attribution = { };
      permissions = {
        allow = [
          "Bash(go build:*)"
          "Bash(go test:*)"
          "Bash(go vet:*)"
          "Bash(go work:*)"
          "Bash(buf:*)"
          "Bash(git diff:*)"
          "Bash(git log:*)"
          "Bash(git status)"
          "Bash(docker compose logs:*)"
          "Bash(docker compose ps)"
          "Bash(jira issue list:*)"
          "Bash(jira issue view:*)"
          "Bash(jira sprint list:*)"
          "Bash(jira board list:*)"
          "Bash(jira epic list:*)"
          "Bash(jira project list:*)"
          "Bash(jira me)"
          "Bash(jira serverinfo)"
        ];
        deny = [
          "Bash(git push:*)"
          "Bash(rm -rf:*)"
        ];
        defaultMode = "plan";
      };
      model = "opus[1m]";
      includeCoAuthoredBy = false;
      enabledPlugins = {
        "cog-code-review@cognite-ai-tools" = true;
        "gopls-lsp@claude-plugins-official" = true;
        "pyright-lsp@claude-plugins-official" = true;
      };
      extraKnownMarketplaces = {
        cognite-ai-tools = {
          source = {
            source = "github";
            repo = "cognitedata/ai-tooling-marketplace";
          };
        };
      };
      tui = "fullscreen";
      voice = {
        enabled = true;
        mode = "hold";
      };
      skipWorkflowUsageWarning = true;
      skipAutoPermissionPrompt = true;
      voiceEnabled = true;
      defaultMode = "acceptEdits";
    };

    context = ''
      # Personal preferences

      - Responses should be concise. No trailing summaries of what you just did.
      - Don't add comments to code unless the logic is non-obvious.
      - Don't add docstrings or type annotations to code you didn't change.
      - When in doubt about scope, do less and ask rather than over-engineer.
      - Prefer editing existing files over creating new ones.

      # Jira

      - Use the `jira` CLI (ankitpokhrel/jira-cli, Jira Cloud at cognitedata.atlassian.net, default project EDG) to look up or update tickets. Login: augustine.theodore@cognite.com.
      - Read-only commands (`jira issue list`, `jira issue view`, `jira sprint list`, `jira board list`, `jira epic list`, `jira project list`, `jira me`, `jira serverinfo`) are pre-approved — run them freely.
      - Use `--plain --raw` on `issue list`/`issue view` for JSON output when parsing results programmatically; omit them for a human-readable table.
      - Mutating commands (`comment add`, `edit`, `assign`, transitions via `issue move`, `create`) will prompt for confirmation — that's intentional, don't work around it. Explain what you're about to change before running one.
    '';
  };
}
