# Shared helpers for the brainfog scripts. Source, don't execute.
# State file contract (written by brainfog-set.sh):
#   {
#     "level": "green" | "yellow" | "red",
#     "setAt": "<ISO 8601 local time>",
#     "expiresAt": <unix epoch seconds>,
#     "config": { "dayBoundaryHour": 4 }   # optional, edit by hand
#   }
# Top-level keys sit on their own line with two-space indent (JSON.stringify(x, null, 2)).

BRAINFOG_FILE="${BRAINFOG_FILE:-$HOME/.claude/brainfog.json}"
BRAINFOG_DEFAULT_LEVEL="green"

# Prints the raw value of a top-level scalar key, quotes stripped.
brainfog_get() {
  [ -f "$BRAINFOG_FILE" ] || return 0
  grep -E "^  \"$1\": *" "$BRAINFOG_FILE" | head -n 1 \
    | sed -E "s/^  \"$1\": *\"?([^\",]*)\"?,?.*$/\1/" | tr -d '\r'
}

# Prints the level in effect now: the stored one, or the default if missing/invalid/expired.
brainfog_effective_level() {
  local level expires now
  level="$(brainfog_get level)"
  expires="$(brainfog_get expiresAt)"
  now="$(date +%s)"
  case "$level" in green|yellow|red) ;; *) echo "$BRAINFOG_DEFAULT_LEVEL"; return ;; esac
  case "$expires" in ''|*[!0-9]*) echo "$BRAINFOG_DEFAULT_LEVEL"; return ;; esac
  if [ "$now" -ge "$expires" ]; then echo "$BRAINFOG_DEFAULT_LEVEL"; else echo "$level"; fi
}

# Prints the epoch of the next day boundary (default 04:00 local time).
brainfog_next_boundary() {
  local hour now h m s secs midnight boundary
  hour="$(grep -E '"dayBoundaryHour": *[0-9]+' "$BRAINFOG_FILE" 2>/dev/null | head -n 1 \
    | sed -E 's/.*"dayBoundaryHour": *([0-9]+).*/\1/')"
  case "$hour" in ''|*[!0-9]*) hour=4 ;; esac
  [ "$hour" -le 23 ] || hour=4
  read -r now h m s <<<"$(date '+%s %H %M %S')"
  secs=$(( 10#$h * 3600 + 10#$m * 60 + 10#$s ))
  midnight=$(( now - secs ))
  boundary=$(( midnight + hour * 3600 ))
  [ "$now" -lt "$boundary" ] || boundary=$(( boundary + 86400 ))
  echo "$boundary"
}

# If the file holds a level that is no longer in effect (expired, unknown or without a valid
# expiry), rewrite it to green so "level" always tells readers like a status line the truth.
# Silent; does nothing when the file is missing or already correct.
brainfog_normalize() {
  [ -f "$BRAINFOG_FILE" ] || return 0
  local stored
  stored="$(brainfog_get level)"
  [ "$stored" = green ] && return 0
  [ "$(brainfog_effective_level)" = green ] || return 0
  bash "$(dirname "${BASH_SOURCE[0]}")/brainfog-set.sh" green >/dev/null 2>&1
}
