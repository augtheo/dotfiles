{ inputs, ... }:
{
  imports = [ inputs.agent-skills.homeManagerModules.default ];

  programs.agent-skills = {
    enable = true;

    # Named upstreams. Each maps to a flake input declared as `flake = false`
    # in the top-level flake.nix. Use `idPrefix` to namespace IDs so multiple
    # sources can expose skills with the same relative path without collision.
    #
    # Alternative: `path = ./some/local/dir;` instead of `input = "name";`.
    # Extra knobs per source:
    #   subdir            = ".";            # where SKILL.md dirs live inside the source
    #   filter.maxDepth   = null;           # null = unlimited, 1 = flat only
    #   filter.nameRegex  = null;           # restrict discovery by regex on rel path
    sources.anthropic = {
      input = "anthropic-skills";
      subdir = "skills";
      idPrefix = "anthropic";
    };

    sources.hunk = {
      input = "hunk";
      subdir = "skills";
    };

    sources.unslop = {
      input = "cursor-plugins";
      subdir = "pstack/skills";
      filter.nameRegex = "unslop";
    };

    skills = {
      # Allowlist of discovered skill IDs (prefixed if idPrefix is set).
      # Run `nix run github:Kyure-A/agent-skills-nix#skills-list` against a
      # configured flake to see the catalog.
      enable = [ ];

      # true             = every discovered skill from every source
      # [ "anthropic" ]  = every skill from listed sources
      # false            = only what's in `enable` / `explicit`
      enableAll = true;

      # Explicit entries let you rename, inject packages, or transform SKILL.md.
      # explicit.my-skill = {
      #   from = "anthropic";
      #   path = "pdf";                # relative to source subdir
      #   rename = "pdf-tools";        # optional new ID
      #   packages = [ pkgs.jq ];      # symlinked into the skill dir
      #   rewriteCommands = true;      # rewrite `jq` -> `./jq` in SKILL.md
      #   transform = { original, dependencies }: dependencies + original;
      # };
      explicit = { };
    };

    # Both default to `symlink-tree` structure at their conventional paths:
    #   claude   -> $HOME/.claude/skills   (respects $CLAUDE_CONFIG_DIR)
    #   opencode -> $HOME/.config/opencode/skills
    # Other available targets: agents, codex, copilot, cursor, windsurf,
    # antigravity, gemini, pi. All default off.
    #
    # Per-target overrides:
    #   dest      = "$HOME/custom/path";
    #   structure = "copy-tree";           # link | symlink-tree | copy-tree
    #   systems   = [ "aarch64-darwin" ];  # gate by system
    targets.claude.enable = true;
    targets.opencode.enable = true;

    # Rsync excludes when syncing. Default keeps `.system` so agents can manage
    # their own generated skills. Set to [] for full declarative ownership.
    # excludePatterns = [ ".system" ];
  };
}
