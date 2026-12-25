#!/usr/bin/env bash
# Install the Digispot SEO plugin for Claude Code: the SEO agent, its skills and
# the Digispot Platform connection.
#
#   curl -fsSL https://raw.githubusercontent.com/digispot-ai/digispot-ai-seo-skills/main/install.sh | bash
#
# It adds this repo as a Claude Code plugin marketplace, installs the plugin, asks
# for a Platform key (optional), and removes the copies older versions of this
# script put in ~/.claude/skills. Safe to re-run.
#
# From a clone, ./install.sh installs the clone itself, for testing changes.
#
# Options:
#   --no-key          don't ask for a Platform key
#   --project <path>  also tell other AI tools working in that site repo about the
#                     plugin (adds a marked block to its AGENTS.md)
#
# Environment:
#   DIGISPOT_PLATFORM_KEY   use this key instead of asking
#   DIGISPOT_PLUGIN_SOURCE  marketplace source (default: the GitHub repo)

set -euo pipefail

MARKETPLACE="digispot-ai"
PLUGIN="digispot"
ID="$PLUGIN@$MARKETPLACE"
KEY_URL="https://app.digispot.ai/settings/connected-apps/mcp"
SKILLS_DIR="${CLAUDE_SKILLS_DIR:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills}"
OLD_SKILLS="seo-audit seo-quick-wins seo-striking-distance seo-content-strategy seo-create-content seo-create-image seo-internal-linking seo-competitor seo-progress-report"

say()  { printf '%s\n' "$*"; }
fail() { printf '✗ %s\n' "$*" >&2; exit 1; }

# Everything runs from main, so a download cut off halfway does nothing.
main() {
  local ask_key=1 project=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --no-key) ask_key=0 ;;
      --project) [ $# -ge 2 ] || fail "usage: install.sh --project <path-to-site-repo>"; project="$2"; shift ;;
      -h|--help) say "usage: install.sh [--no-key] [--project <path-to-site-repo>]"; return 0 ;;
      *) fail "unknown option: $1" ;;
    esac
    shift
  done
  [ -z "$project" ] || [ -d "$project" ] || fail "no such folder: $project"

  command -v claude >/dev/null 2>&1 \
    || fail "Claude Code isn't installed. Get it at https://claude.com/claude-code, then run this again."
  claude plugin --help >/dev/null 2>&1 \
    || fail "This Claude Code is too old for plugins. Run 'claude update', then run this again."

  local self="" source
  if [ -n "${BASH_SOURCE[0]:-}" ]; then
    self="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)" || self=""
  fi
  if [ -n "${DIGISPOT_PLUGIN_SOURCE:-}" ]; then source="$DIGISPOT_PLUGIN_SOURCE"
  elif [ -n "$self" ] && [ -f "$self/.claude-plugin/marketplace.json" ]; then source="$self"
  else source="digispot-ai/digispot-ai-seo-skills"
  fi

  say "Installing the Digispot SEO plugin…"
  install_plugin "$source"
  remove_old_copies
  [ "$ask_key" = 0 ] || connect_platform
  [ -z "$project" ] || setup_project "$project"

  say ""
  say "Done. Restart Claude Code, then ask for anything, for example:"
  say "    What should I fix first on my site?"
  say "For a session that is only about SEO: claude --agent digispot:digispot-seo"
  say "Using the Spider app? Open your project there and choose Connect AI agent."
}

# Two steps rather than 'install --marketplace', which older versions don't have.
install_plugin() {
  local out
  out="$(claude plugin marketplace add "$1" </dev/null 2>&1)" || fail "could not add the plugin source: $out"
  out="$(claude plugin marketplace update "$MARKETPLACE" </dev/null 2>&1)" || say "  ! could not refresh the plugin list: $out"
  out="$(claude plugin install "$ID" --scope user </dev/null 2>&1)" || fail "could not install the plugin: $out"
  # Already installed? Then the line above changed nothing, so move it to the latest.
  out="$(claude plugin update "$ID" </dev/null 2>&1)" || say "  ! could not check for a newer version: $out"
  say "  ✓ agent and skills"
}

# Older versions copied or linked each skill into ~/.claude/skills. Left there,
# every skill would show up twice. Only touch folders that are clearly ours.
remove_old_copies() {
  local name path removed=0
  for name in $OLD_SKILLS; do
    path="$SKILLS_DIR/$name"
    if [ -L "$path" ]; then
      case "$(readlink "$path")" in
        */skills/"$name"|*/skills/"$name"/) ;;
        *) continue ;;
      esac
      case "$(readlink "$path")" in *digispot*) rm "$path"; removed=$((removed + 1)) ;; esac
    elif [ -f "$path/SKILL.md" ] && [ -f "$path/FOUNDATIONS.md" ] \
      && head -1 "$path/FOUNDATIONS.md" | grep -q '^# SEO MCP Foundations'; then
      rm -rf "$path"; removed=$((removed + 1))
    fi
  done
  [ "$removed" = 0 ] || say "  ✓ removed $removed skill(s) from the old install"
}

connect_platform() {
  local key="${DIGISPOT_PLATFORM_KEY:-}"
  if [ -z "$key" ]; then
    if claude mcp get digispot-seo </dev/null 2>/dev/null | grep -q 'mcp\.digispot\.ai'; then
      say "  ✓ Platform already connected, kept as it is"
      return 0
    fi
    if ! { : </dev/tty; } 2>/dev/null; then
      say "  - no Platform key set. Add one later with: /plugin configure $ID"
      return 0
    fi
    say ""
    say "Digispot Platform key (starts with mcp_). Create one at:"
    say "    $KEY_URL"
    printf 'Paste it here, or press Enter to skip: '
    IFS= read -rs key </dev/tty || key=""
    say ""
  fi
  key="$(printf '%s' "$key" | tr -d '[:space:]')"
  if [ -z "$key" ]; then
    say "  - skipped. Add one later with: /plugin configure $ID"
    return 0
  fi
  case "$key" in
    mcp_*) ;;
    *) say "  ! that isn't a Platform key (they start with mcp_), so it wasn't saved."
       say "    Add it later with: /plugin configure $ID"; return 0 ;;
  esac
  case "$key" in *[!A-Za-z0-9_.-]*) say "  ! that key has unexpected characters, so it wasn't saved."; return 0 ;; esac
  # stdin, not an argument: arguments are visible to other programs.
  if printf '{"platform_key":"%s"}' "$key" | claude plugin configure "$ID" --values-stdin >/dev/null 2>&1; then
    say "  ✓ Platform key saved"
  else
    say "  ! could not save the key. Add it in Claude Code with: /plugin configure $ID"
  fi
}

setup_project() {
  local dir file begin end block
  dir="$(cd "$1" && pwd)"; file="$dir/AGENTS.md"
  begin='<!-- digispot-seo:begin'; end='<!-- digispot-seo:end -->'
  block="$(claude plugin list --json </dev/null 2>/dev/null | tr ',' '\n' \
    | grep -o '"installPath": *"[^"]*/digispot-ai/digispot/[^"]*"' | head -1 | sed 's/.*: *"//; s/"$//' || true)"
  block="$block/_shared/AGENTS-template.md"
  [ -f "$block" ] || fail "could not find the installed plugin's files"

  if [ -f "$file" ] && grep -q "^$begin" "$file"; then
    # Without the end marker, replacing the block would drop everything after it.
    grep -q "^$end" "$file" || fail "$file has '$begin' but no '$end' line. Restore that line, or delete the block, and run this again."
    awk -v tmpl="$block" -v begin="$begin" -v end="$end" '
      index($0, begin) == 1 { skip = 1; while ((getline line < tmpl) > 0) print line; close(tmpl); next }
      index($0, end) == 1   { skip = 0; next }
      !skip { print }
    ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
  elif [ -f "$file" ]; then
    { printf '\n'; cat "$block"; } >> "$file"
  else
    cp "$block" "$file"
  fi
  # Claude Code reads CLAUDE.md, not AGENTS.md.
  if [ ! -f "$dir/CLAUDE.md" ]; then printf '@AGENTS.md\n' > "$dir/CLAUDE.md"
  elif ! grep -q '^@AGENTS\.md' "$dir/CLAUDE.md"; then printf '\n@AGENTS.md\n' >> "$dir/CLAUDE.md"
  fi
  say "  ✓ $dir set up. Commit AGENTS.md and CLAUDE.md to share it with your team."
}

main "$@"
