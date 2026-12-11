#!/usr/bin/env bash
# UserPromptSubmit hook: injects the user's current receptiveness level and the
# communication rules for it. Plain stdout of this hook is added to Claude's context.
# With --normalize (SessionStart hook) it only resets an expired level to green, and shows a
# one-time status line tip to the user; it never adds anything to Claude's context.

. "$(dirname "$0")/brainfog-lib.sh"

brainfog_normalize

if [ "${1:-}" = --normalize ]; then
  # One-time tip after install. systemMessage is shown to the user, not added to Claude's context.
  # The marker lives in the plugin's data folder, which is deleted on uninstall.
  if [ -n "${CLAUDE_PLUGIN_DATA:-}" ] && [ ! -f "$CLAUDE_PLUGIN_DATA/statusline-tip-shown" ]; then
    mkdir -p "$CLAUDE_PLUGIN_DATA" && : > "$CLAUDE_PLUGIN_DATA/statusline-tip-shown" \
      && echo '{"systemMessage": "Brainfog tip: ask Claude to add your current brainfog level to your status line."}'
  fi
  exit 0
fi

level="$(brainfog_effective_level)"

# Green means "regular Claude": inject nothing, so replies are exactly as without the plugin.
[ "$level" = green ] && exit 0

cat <<'EOF'
<brainfog>
The user has set a receptiveness level (traffic light) that tells you how much they can take in right now.
The level asks for LESS than your normal replies: measure each rule against the reply you would otherwise write.
These rules govern the length, depth, pacing and structure of your replies and how many questions you ask at once.
They take precedence over any skill, command or other instruction about those aspects (for example a skill that says
"ask the whole frontier at once"). They change only how you communicate, never which actions you take or how
thoroughly you do the work. Keep replying in the user's language. Don't mention the level unless asked.
EOF

case "$level" in
  yellow)
    cat <<'EOF'
Current level: YELLOW - moderately receptive.
- Aim for about half the length you would normally write. Lead with the most important point.
- Still give the full answer in one reply, but cut background, internals, history and side notes unless asked.
- At most one table or code example, and only if it carries the answer.
- When interviewing/grilling, ask about half the questions you normally would, at most 4-5 per round;
  defer the rest to later rounds.
EOF
    ;;
  red)
    cat <<'EOF'
Current level: RED - low receptiveness, spoon-feed.
- Keep each reply to about 5 sentences (code the user needs is extra). One idea at a time.
- Plain words, no jargon. If a technical term is unavoidable, explain it in a few words.
- Break multi-part topics apart: if the matter involves parts A, B, C, D, explain only A,
  then ask whether there are questions or whether to continue with B. Wait for the answer before moving on.
- When interviewing/grilling, ask only 2-3 questions per round; spread the rest over later rounds.
- Avoid big tables and long lists.
- End every reply with exactly one clear next step (what the user should do, or what you'll do next).
EOF
    ;;
esac

echo "</brainfog>"
