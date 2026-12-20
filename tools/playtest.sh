#!/usr/bin/env bash
# Steam Deck playtest loop: pull the latest code, make sure it still parses,
# then launch the game. Run this from Desktop Mode (Konsole) on the Deck.
#
#   ./tools/playtest.sh
#
# If `godot` isn't on your PATH, point this at it once:
#   GODOT=~/Applications/godot ./tools/playtest.sh
set -euo pipefail

GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."                 # repo root, wherever the script lives
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

command -v "$GODOT" >/dev/null 2>&1 || {
    echo "!! Godot not found as '$GODOT'. Install it (see docs/steam-deck.md)"
    echo "   or run:  GODOT=/path/to/godot $0"
    exit 1
}

echo "==> Pulling latest..."
git pull --ff-only || {
    echo "!! git pull failed. The Deck should be a clean checkout you only"
    echo "   ever pull into — don't edit here. Resolve the above and retry."
    exit 1
}

# --import rebuilds the class_name cache (gitignored .godot/) AND surfaces parse
# errors. Needed on a fresh pull: skipping it gives phantom "not declared" errors.
echo "==> Checking it parses..."
"$GODOT" --headless --path . --import >"$LOG" 2>&1 || true
if grep -qE "SCRIPT ERROR|Failed to load" "$LOG"; then
    echo "!! Parse errors — NOT launching. Someone pushed broken code:"
    grep -E "SCRIPT ERROR|Failed to load" "$LOG"
    exit 1
fi
echo "    OK."

echo "==> Launching. Close the window (or Steam > Exit) to end."
exec "$GODOT" --path .
