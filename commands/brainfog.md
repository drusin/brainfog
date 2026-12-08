---
description: Set your brainfog level (green, yellow, red) - without an argument, pick it from a list
argument-hint: "[green|yellow|red]"
allowed-tools: Bash(bash:*), AskUserQuestion
---

!`bash "${CLAUDE_PLUGIN_ROOT}/scripts/brainfog-set.sh" $ARGUMENTS`

If the output above says the level was set: confirm it to the user in one short line, in their language. Nothing else.

If it shows the current level instead (no argument was given): call AskUserQuestion with exactly one question,
header "Brainfog", question "How receptive are you right now?", multiSelect false, and these three options in
this order (append " (current)" to the label of the current level). Translate the question, labels and descriptions
into the user's language:
- label "🟢 Green", description "Detailed, technical, everything at once"
- label "🟡 Yellow", description "Compact, most important first"
- label "🔴 Red", description "Short, simple, step by step"

Then run the change command shown in the output with green, yellow or red for the chosen option, and confirm the
new level in one short line. If the user picks something else or cancels, change nothing and say so in one line.
