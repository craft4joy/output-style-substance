#!/usr/bin/env bash
# output-style-substance installer for Claude Code
#
# Install and activate:
#   curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh | bash
#
# Install and add the per-turn reminder hook:
#   ... | bash -s -- --enforce
#
# Print the style body without Claude Code frontmatter:
#   ... | bash -s -- --body
set -euo pipefail

CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
RAW="${RAW:-https://raw.githubusercontent.com/craft4joy/output-style-substance/main}"
STYLE="substance"

usage() {
  cat <<EOF
Usage: install.sh [--enforce] | --body | --list | --help

  (no options)  Install output-styles/substance.md and activate Substance
  --enforce     Also install a UserPromptSubmit hook that reinforces the style each turn
  --body        Print the style body without frontmatter, for other agents
  --list        Print the style name
EOF
}

fetch() { # fetch <remote-path> <local-path>
  if [ -f "$SELF_DIR/$1" ]; then
    mkdir -p "$(dirname "$2")"
    cp "$SELF_DIR/$1" "$2"
  else
    curl -fsSL "$RAW/$1" -o "$2"
  fi
}

install_style() {
  mkdir -p "$CLAUDE_DIR/output-styles"
  fetch "output-styles/$STYLE.md" "$CLAUDE_DIR/output-styles/$STYLE.md"
  echo "installed: $CLAUDE_DIR/output-styles/$STYLE.md"
}

print_body() {
  local tmp
  tmp="$(mktemp)"
  fetch "output-styles/$STYLE.md" "$tmp"
  awk 'body {print} /^---$/ {n++; if (n == 2) body = 1}' "$tmp"
  rm -f "$tmp"
}

install_enforce_hook() {
  mkdir -p "$CLAUDE_DIR/hooks"
  fetch "hooks/substance-reminder.sh" "$CLAUDE_DIR/hooks/substance-reminder.sh"
  chmod +x "$CLAUDE_DIR/hooks/substance-reminder.sh"

  local settings="$CLAUDE_DIR/settings.json"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$settings" "$CLAUDE_DIR/hooks/substance-reminder.sh" <<'PY'
import json, os, sys
path, cmd = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
hooks = data.setdefault("hooks", {}).setdefault("UserPromptSubmit", [])
if not any(h.get("command") == cmd
           for group in hooks for h in group.get("hooks", [])):
    hooks.append({"hooks": [{"type": "command", "command": cmd}]})
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
    echo "installed: $CLAUDE_DIR/hooks/substance-reminder.sh (registered in $settings)"
  else
    echo "python3 not found. Register the hook manually in $settings:"
    echo '  {"hooks":{"UserPromptSubmit":[{"hooks":[{"type":"command","command":"'"$CLAUDE_DIR"'/hooks/substance-reminder.sh"}]}]}}'
  fi
}

activate() {
  local file="$CLAUDE_DIR/output-styles/$STYLE.md"
  local style_name
  style_name=$(sed -n 's/^name:[[:space:]]*//p' "$file" | head -1)
  [ -n "$style_name" ] || { echo "warning: no name in frontmatter, skipping activation"; return; }

  local settings="$CLAUDE_DIR/settings.json"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$settings" "$style_name" <<'PY'
import json, os, sys
path, name = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
data["outputStyle"] = name
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
    echo "active style: $style_name (written to $settings)"
    echo "Start a new Claude Code session, or run /clear, to apply it."
  else
    echo "python3 not found. Activate manually with /config -> Output style -> $style_name"
  fi
}

# When run from a local checkout, install from local files instead of curl.
SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-/dev/null}")" 2>/dev/null && pwd || echo /nonexistent)"
[ -f "$SELF_DIR/output-styles/$STYLE.md" ] || SELF_DIR=/nonexistent

ENFORCE=0
for arg in "$@"; do
  case "$arg" in
    --enforce) ENFORCE=1 ;;
    --body)
      print_body
      exit 0
      ;;
    --list)
      printf '%s\n' "$STYLE"
      exit 0
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $arg"
      usage
      exit 1
      ;;
  esac
done

install_style
[ "$ENFORCE" = 1 ] && install_enforce_hook
activate
