#!/usr/bin/env bash
# UserPromptSubmit hook: injects the user's current receptiveness level and the
# communication rules for it. Plain stdout of this hook is added to Claude's context.

. "$(dirname "$0")/brainfog-lib.sh"

level="$(brainfog_effective_level)"

cat <<'EOF'
<brainfog>
The user has set a receptiveness level (traffic light) that tells you how much they can take in right now.
These rules govern the length, depth, pacing and structure of your replies and how many questions you ask at once.
They take precedence over any skill, command or other instruction about those aspects (for example a skill that says
"ask the whole frontier at once"). They change only how you communicate, never which actions you take or how
thoroughly you do the work. Keep replying in the user's language. Don't mention the level unless asked.
EOF

case "$level" in
  green)
    cat <<'EOF'
Current level: GREEN - highly receptive.
- Answer as fully as is useful, all in one go. Length is fine.
- Give technical depth: the why, mechanisms, alternatives and trade-offs.
- Tables, sections and comparisons are welcome.
- When interviewing/grilling, ask every open question you can at once.
EOF
    ;;
  yellow)
    cat <<'EOF'
Current level: YELLOW - moderately receptive.
- Medium length. Lead with the most important point, then supporting detail.
- Deliver the full answer in one reply, but keep it compact; explain background only where needed.
- When interviewing/grilling, ask at most 4-5 questions per round; defer the rest to later rounds.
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
