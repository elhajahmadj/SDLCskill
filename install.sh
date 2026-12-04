#!/usr/bin/env bash
# Installs the SDLC skill bundle into a Claude Code skills directory.
#
# Works two ways:
#   * Run from a clone/download — copies from the ./skills folder next to it.
#   * Run standalone (remote one-liner) — downloads the repo zip from GitHub.
#
# Usage:
#   ./install.sh                                  # all skills -> ~/.claude/skills (user scope)
#   ./install.sh --scope project --project-path /path/to/app
#   ./install.sh --skills sdlc-skill,project-scaffold
#   ./install.sh --force                          # suppress per-item notices
#
# Remote one-liner (no clone):
#   curl -fsSL https://raw.githubusercontent.com/elhajahmadj/SDLCskill/main/install.sh | bash
set -euo pipefail

REPO="elhajahmadj/SDLCskill"
BRANCH="main"

SCOPE="user"
PROJECT_PATH="$(pwd)"
SKILLS=""
FORCE=0

c_cyan=$'\033[36m'; c_green=$'\033[32m'; c_yellow=$'\033[33m'; c_reset=$'\033[0m'
step() { printf '%s==> %s%s\n' "$c_cyan" "$1" "$c_reset"; }
ok()   { printf '    %s%s%s\n' "$c_green" "$1" "$c_reset"; }
warn() { printf '    %s%s%s\n' "$c_yellow" "$1" "$c_reset"; }
die()  { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

# --- parse args ---------------------------------------------------------------
while [ $# -gt 0 ]; do
  case "$1" in
    --scope)        SCOPE="${2:-}"; shift 2 ;;
    --project-path) PROJECT_PATH="${2:-}"; shift 2 ;;
    --skills)       SKILLS="${2:-}"; shift 2 ;;
    --force)        FORCE=1; shift ;;
    -h|--help)      grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)              die "Unknown option: $1" ;;
  esac
done
[ "$SCOPE" = "user" ] || [ "$SCOPE" = "project" ] || die "--scope must be 'user' or 'project'."

# --- 1. locate source skills (local clone, else download) ---------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
TMP_ROOT=""
cleanup() { [ -n "${TMP_ROOT:-}" ] && [ -d "$TMP_ROOT" ] && rm -rf "$TMP_ROOT"; return 0; }
trap cleanup EXIT

if [ -d "$SCRIPT_DIR/skills" ]; then
  SRC_SKILLS="$SCRIPT_DIR/skills"
  step "Using skills from this folder: $SRC_SKILLS"
else
  step "No local ./skills found - downloading $REPO ($BRANCH) from GitHub..."
  command -v curl >/dev/null 2>&1 || die "curl is required for the remote install."
  command -v unzip >/dev/null 2>&1 || die "unzip is required for the remote install."
  TMP_ROOT="$(mktemp -d)"
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.zip" -o "$TMP_ROOT/bundle.zip" \
    || die "Failed to download the bundle."
  unzip -q "$TMP_ROOT/bundle.zip" -d "$TMP_ROOT" || die "Failed to extract the bundle."
  EXTRACTED="$(find "$TMP_ROOT" -maxdepth 1 -type d -name 'SDLCskill-*' | head -n1)"
  [ -n "$EXTRACTED" ] || die "Could not find the extracted bundle folder."
  SRC_SKILLS="$EXTRACTED/skills"
  [ -d "$SRC_SKILLS" ] || die "Downloaded bundle has no 'skills' folder."
  ok "Downloaded to $SRC_SKILLS"
fi

# --- 2. resolve destination ---------------------------------------------------
if [ "$SCOPE" = "user" ]; then
  DEST="$HOME/.claude/skills"
else
  [ -d "$PROJECT_PATH" ] || die "--project-path '$PROJECT_PATH' does not exist."
  DEST="$(cd "$PROJECT_PATH" && pwd)/.claude/skills"
fi
step "Installing to ($SCOPE scope): $DEST"
mkdir -p "$DEST"

# --- 3. select + copy skills (idempotent) -------------------------------------
in_list() { case ",$SKILLS," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }

installed=0
for dir in "$SRC_SKILLS"/*/; do
  name="$(basename "$dir")"
  if [ -n "$SKILLS" ] && ! in_list "$name"; then continue; fi
  target="$DEST/$name"
  verb="installed"; [ -d "$target" ] && { rm -rf "$target"; verb="updated"; }
  cp -R "$dir" "$target"
  installed=$((installed + 1))
  [ "$FORCE" -eq 1 ] || ok "$verb  $name"
done
[ "$installed" -gt 0 ] || die "No matching skills to install."

# report any requested-but-missing skill names
if [ -n "$SKILLS" ]; then
  IFS=',' read -ra want <<< "$SKILLS"
  for w in "${want[@]}"; do [ -d "$SRC_SKILLS/$w" ] || warn "Skipped '$w' - not found in the bundle."; done
fi

# --- 3b. install agents (if present and no subset given) ----------------------
agents_installed=0
SRC_AGENTS="$(dirname "$SRC_SKILLS")/agents"
if [ -d "$SRC_AGENTS" ] && [ -z "$SKILLS" ]; then
  AGENT_DEST="$(dirname "$DEST")/agents"
  mkdir -p "$AGENT_DEST"
  for f in "$SRC_AGENTS"/*.md; do
    [ -e "$f" ] || continue
    cp -f "$f" "$AGENT_DEST/$(basename "$f")"
    agents_installed=$((agents_installed + 1))
    [ "$FORCE" -eq 1 ] || ok "agent    $(basename "$f" .md)"
  done
  [ "$agents_installed" -gt 0 ] && step "Installed $agents_installed agent(s) to $AGENT_DEST"
fi

# --- 4. summary ---------------------------------------------------------------
extra=""; [ "$agents_installed" -gt 0 ] && extra=" + $agents_installed agent(s)"
step "Done - $installed skill(s)$extra installed to $DEST"
echo
echo "Next: open a project in Claude Code and invoke the conductor, e.g."
echo "      'scaffold a new project'  (greenfield)"
echo "      'implement feature X'      (existing project)"
echo "The sdlc-skill conductor sequences the rest."
