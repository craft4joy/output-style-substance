#!/bin/sh
# substance-reminder - a UserPromptSubmit hook for the Substance output style.
#
# Claude Code reinforces its built-in styles every turn. This hook gives the
# custom Substance style the same reminder. It stays silent when Substance is
# not the active style.

settings="${CLAUDE_DIR:-$HOME/.claude}/settings.json"
[ -f "$settings" ] || exit 0

if command -v python3 >/dev/null 2>&1; then
  style=$(python3 -c 'import json,sys
try:
    print(json.load(open(sys.argv[1])).get("outputStyle") or "")
except Exception:
    pass' "$settings")
else
  style=$(sed -n 's/.*"outputStyle"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$settings" | head -1)
fi

[ "$style" = "Substance" ] || exit 0

echo "Substance output style is active. Remember to follow the specific guidelines for this style."
