# agentic-ledger toolkit, on the fleet's shared repo shape (github:ismailkattakath/repo-kit).
#
#   nix develop          → poppler (pdfinfo/pdftotext/pdfimages), python3, uv, gh, git
#   nix fmt              → treefmt (nixfmt + ruff-format)
#   nix flake check      → treefmt + toolchain-complete + the generated-file drift checks
#                          + project-gate (OFFLINE: every skill script compiles, and
#                          link_sources.py answers --help)
#   nix run .#write-files → regenerate LICENSE, .envrc, .editorconfig, devcontainer.json
#
# NOT in the shell on purpose: Beancount and Fava. The `beancount` plugin builds and serves the
# journal with the fleet's own pin (ADR-0004: "nix-config is the existing installer"); a second
# pin here could build a different journal than the one the plugin reviews.
{
  description = "agentic-ledger — personal financial affairs run from Claude Code, read-only on every portal";

  inputs = {
    repo-kit.url = "github:ismailkattakath/repo-kit";
    nixpkgs.follows = "repo-kit/nixpkgs";
    flake-parts.follows = "repo-kit/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, repo-kit, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ repo-kit.flakeModules.default ];

      repoKit = {
        name = "agentic-ledger";
        license = {
          spdx = "MIT";
          year = "2026";
          holder = "Ismail Kattakath";
        };
        # The repo-shape check: CLAUDE.md, the attribution block, LICENSE, the shared CI jobs
        # and kattakath/.github pins no more than one release behind.
        shape = {
          enable = true;
          # The thin callers must equal repo-kit's template copies (pins and per-repo inputs aside).
          callers = [
            "arm-dependabot.yml"
            "status-labels.yml"
            "update-flake-lock.yml"
          ];
        };
        # .claude/settings.json is generated: these keys plus the kit's attribution block.
        claude = {
          enable = true;
          settings = {
            enabledMcpjsonServers = [ ];
            # The generic tick method; this repo's evidence table is CLAUDE.md § Tick evidence.
            enabledPlugins."tick-checklist@kattakath" = true;
            permissions = {
              allow = [
                "Read(./docs/**)"
                "Read(./.claude/**)"
                "Bash(pdfinfo *)"
                "Bash(pdftotext *)"
                "Bash(pdfimages *)"
                "Bash(bean-check *)"
                "Bash(bean-query *)"
              ];
              deny = [
                "Read(./.env)"
                "Read(./.env.*)"
                "Read(./.envrc.local)"
                "Edit(./.envrc.local)"
                "Bash(secret reveal *)"
                "Bash(secret exec *)"
                "Bash(secret copy *)"
                "Bash(secret set *)"
                # The user-scope deniedMcpServers already blocks this whole connector, but it
                # does not load in Codespaces or on another machine; this copy guards there.
                "mcp__claude_ai_Google_Drive__share_file"
              ];
            };
          };
        };
      };

      perSystem =
        { lib, pkgs, ... }:
        {
          repoKit = {
            devPackages = with pkgs; [
              poppler-utils
              python3
              uv
              gh
              git
            ];
            # Binaries the skills shell out to. A package name is not a binary name
            # (poppler-utils ships pdfinfo) — that map is what toolchain-complete guards.
            requiredBins = [
              "pdfinfo"
              "pdftotext"
              "pdfimages"
              "python3"
              "uv"
              "gh"
              "git"
            ];
            # The operator points LEDGER_DRIVE_DIR at the finance folder in a gitignored
            # .envrc.local, which the generated .envrc sources before `use flake`.
            shellHook = ''
              [ -n "''${LEDGER_DRIVE_DIR:-}" ] || echo "agentic-ledger: LEDGER_DRIVE_DIR is unset (set it in .envrc.local; CLAUDE.md § Where the data lives)"
            '';
          };

          treefmt = {
            programs.ruff-format.enable = true;
            settings.global.excludes = [
              "*.lock"
              "flake.lock"
              "result"
              "result-*"
            ];
          };

          # Offline: no Drive, no portal. Each command on its own line — under the builder's
          # `set -e` a failing `a` in an `a && b` list does not stop the script.
          checks.project-gate =
            let
              gateSrc = lib.fileset.toSource {
                root = ./.;
                fileset = ./.claude/skills;
              };
            in
            pkgs.runCommandLocal "project-gate" { nativeBuildInputs = [ pkgs.python3 ]; } ''
              cp -R ${gateSrc}/. gate
              chmod -R u+w gate
              find gate -name '*.py' -print0 | xargs -0 python3 -m py_compile
              python3 gate/.claude/skills/sync-transactions/link_sources.py --help > /dev/null
              touch "$out"
            '';
        };
    };
}
