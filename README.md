# Brainfog

Tell Claude Code how receptive you are right now — with a traffic light.

| Level | Claude's replies |
|---|---|
| 🟢 **Green** (default) | Regular Claude. The plugin does nothing. |
| 🟡 **Yellow** | About half as long as usual, most important point first, still one complete reply. Grilling asks about half the usual questions (at most 4–5 per round). |
| 🔴 **Red** | ~5 sentences, plain words, one part at a time (explains A, asks before moving to B), one clear next step. Grilling asks 2–3 questions per round. |

The level only changes how Claude *communicates*, not what it does. The rules override skill instructions
about length and question count. A level you set lasts until the next day boundary (04:00 by default), then
falls back to green.

## Usage

```
/brainfog red      # also: yellow, green — or r, y, g
/brainfog          # pick the level from a list (arrow keys + Enter)
```

## How it works

```
/brainfog ─────────────writes──▶  ~/.claude/brainfog.json
SessionStart hook ─────resets expired level to green──▶  (same file)
UserPromptSubmit hook ─reads, resets if expired──▶  injects the level's rules into the prompt (nothing at green)
```

Nothing runs at the day boundary itself. Instead, when a session starts and on every prompt, the hook
rewrites an expired level to `green`, so `level` in the file is always the level in effect. A session left
open overnight shows the old level until its next prompt.

Needs `bash` — on Windows, the Git Bash that Claude Code already uses.

## Install

```
/plugin marketplace add drusin/brainfog
/plugin install brainfog@brainfog
```

`drusin/brainfog` is short for https://github.com/drusin/brainfog. A local clone works too: pass its path instead.

Takes effect in the next session. The first session shows a one-time tip that you can ask Claude to add
the level to your status line (see [Status line](#status-line)).

## State file

`~/.claude/brainfog.json` (override with the `BRAINFOG_FILE` env var):

```json
{
  "level": "red",
  "setAt": "2026-12-08T21:30:00+01:00",
  "expiresAt": 1796785200,
  "config": {
    "dayBoundaryHour": 4
  }
}
```

| Key | Meaning |
|---|---|
| `level` | The level in effect: `green`, `yellow` or `red`. Expired levels are rewritten to `green`. |
| `setAt` | When the level was last written (local time). Informational only. |
| `expiresAt` | When the level expires, as a Unix timestamp (seconds since 1970): the next day boundary after `setAt`. |
| `config` | Optional, edited by hand. `dayBoundaryHour` (0–23, default 4) is when a set level expires. Kept when the level changes. |

Written by `/brainfog` and by the hook (when it resets an expired level). Keep top-level keys on their own
line with two-space indent; the bash scripts rely on it.

### Status line

Not part of the plugin, but easy: ask Claude to add it, or read `level` yourself, since the plugin keeps it
current. This snippet needs `jq`:

```bash
case "$(jq -r '.level // "green"' ~/.claude/brainfog.json 2>/dev/null)" in
  yellow) echo -n "🟡" ;; red) echo -n "🔴" ;; *) echo -n "🟢" ;; esac
```

## Why no tray app?

A Claude desktop-app artifact with tray icon and global hotkeys was tried. It needs file access ("full-access")
to hand the level to the hook, which organisations can disable, and hooks are not allowed to read artifact
data through the Artifacts MCP server. A native tray helper would work but was out of scope.
