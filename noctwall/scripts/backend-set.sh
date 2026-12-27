#!/usr/bin/env bash
set -euo pipefail
NEW="${1:-}"
[ -n "$NEW" ] || exit 0

# Palette generators (matugen/pywal/wallust) run detached so they never
# block the shader transition; with the default engine "noctalia" the tool
# is a no-op. It only derives colours -- the wallpaper is set below, once.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PALETTE_TOOL="$SCRIPT_DIR/../bin/noctwall-palette"
if [ -f "$PALETTE_TOOL" ]; then
    nohup python3 "$PALETTE_TOOL" "$NEW" >/dev/null 2>&1 &
elif command -v noctwall-palette >/dev/null 2>&1; then
    nohup noctwall-palette "$NEW" >/dev/null 2>&1 &
fi

if pgrep -x noctalia >/dev/null 2>&1 && command -v noctalia >/dev/null 2>&1; then
    noctalia msg wallpaper-set "$NEW"
elif pgrep -x swww-daemon >/dev/null 2>&1 && command -v swww >/dev/null 2>&1; then
    swww img "$NEW" --transition-type none
elif pgrep -x hyprpaper >/dev/null 2>&1 && command -v hyprctl >/dev/null 2>&1; then
    hyprctl hyprpaper preload "$NEW" >/dev/null 2>&1 || true
    hyprctl hyprpaper wallpaper ",$NEW" >/dev/null
fi
