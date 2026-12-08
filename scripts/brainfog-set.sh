#!/usr/bin/env bash
# Sets the brainfog level (green|yellow|red) until the next day boundary, keeping any
# "config" block in the file. Without an argument, prints the current level.

. "$(dirname "$0")/brainfog-lib.sh"

arg="$(echo "${1:-}" | tr '[:upper:]' '[:lower:]')"
case "$arg" in
  g) arg=green ;;
  y) arg=yellow ;;
  r) arg=red ;;
esac

if [ -z "$arg" ]; then
  echo "brainfog: current level is $(brainfog_effective_level)"
  echo "brainfog: to change it run: bash \"$0\" <green|yellow|red>"
  exit 0
fi

case "$arg" in
  green|yellow|red) ;;
  *) echo "brainfog: unknown level '$1' - use green, yellow or red" >&2; exit 1 ;;
esac

expires="$(brainfog_next_boundary)"
set_at="$(date +%Y-%m-%dT%H:%M:%S%z | sed -E 's/([0-9]{2})([0-9]{2})$/\1:\2/')"

rest=""
if [ -f "$BRAINFOG_FILE" ]; then
  # Everything except the opening brace and the keys we rewrite: i.e. config and the closing brace.
  rest="$(sed -e '1d' -e '/^  "level":/d' -e '/^  "setAt":/d' -e '/^  "expiresAt":/d' "$BRAINFOG_FILE" | tr -d '\r')"
fi
case "$(echo "$rest" | tr -d '[:space:]')" in
  ''|'}') sep=""; rest="}" ;;
  *) sep="," ;;
esac

mkdir -p "$(dirname "$BRAINFOG_FILE")"
tmp="$BRAINFOG_FILE.tmp.$$"
{
  echo "{"
  echo "  \"level\": \"$arg\","
  echo "  \"setAt\": \"$set_at\","
  echo "  \"expiresAt\": $expires$sep"
  echo "$rest"
} > "$tmp" && mv -f "$tmp" "$BRAINFOG_FILE"

echo "brainfog: level set to $arg until $(date -d "@$expires" '+%a %H:%M' 2>/dev/null || date -r "$expires" '+%a %H:%M' 2>/dev/null || echo "epoch $expires")"
