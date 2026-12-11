# Brainfog

Tell Claude Code how receptive you are right now — with a traffic light.

| Level | Claude's replies |
|---|---|
| 🟢 **Green** (default) | Regular Claude. The plugin adds nothing. |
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
/brainfog  ──writes──▶  ~/.claude/brainfog.json  ◀──reads──  UserPromptSubmit hook
                                                             (injects the level's rules into every prompt; nothing at green)
```

Nothing runs at the day boundary itself. Instead, when a session starts and on every prompt, the hook
rewrites an expired level to `green`, so `level` in the file is the level in effect. A session left open
overnight shows the old level until its next prompt.

Needs `bash` — on Windows, the Git Bash that Claude Code already uses.

## Install

```
/plugin marketplace add <path-or-git-url-of-this-repo>
/plugin install brainfog@brainfog
```

Takes effect in the next session.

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

`config` is optional and edited by hand; `dayBoundaryHour` (0–23) is when a set level expires.
Keep top-level keys on their own line with two-space indent; the bash scripts rely on it.

### Status line

Not part of the plugin, but easy: the plugin keeps `level` current, so just read it.

```bash
case "$(jq -r '.level // "green"' ~/.claude/brainfog.json 2>/dev/null)" in
  yellow) echo -n "🟡" ;; red) echo -n "🔴" ;; *) echo -n "🟢" ;; esac
```

## Why no tray app?

A Claude desktop-app artifact with tray icon and global hotkeys was tried. It needs file access ("full-access")
to hand the level to the hook, which organisations can disable, and hooks are not allowed to read artifact
data through the Artifacts MCP server. A native tray helper would work but was out of scope.
