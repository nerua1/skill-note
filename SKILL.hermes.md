---
name: note
version: 1.1.0
description: Persistent notes that survive conversation compaction — Hermes-native via memory tool
compatible-with: hermes-agent
---

# Note Skill — Hermes Edition

Save important context that survives conversation compaction and session restarts. Uses Hermes-native `memory()` tool — no external files, no scripts needed.

## What It Does

- Saves critical facts to persistent memory
- Survives context window compaction
- Auto-injected into every future turn
- Three tiers: priority, working, permanent

## Usage (Hermes)

### Save a working note
```
memory(action='add', target='memory', content='Found auth bug in UserContext - missing useEffect dependency')
```

### Save a priority fact
```
memory(action='add', target='memory', content='CRITICAL: Project uses pnpm, not npm. All commands must use pnpm.')
```

### Save a permanent user preference
```
memory(action='add', target='user', content='Prefers Polish language responses. Raw output style - no unicode symbols.')
```

### Update existing note
```
memory(action='replace', old_text='Project uses', content='Project uses pnpm v9 with workspaces')
```

### Remove outdated note
```
memory(action='remove', old_text='Found auth bug')
```

## Memory Tiers

| Tier | Hermes Target | Use For | Persistence |
|------|--------------|---------|-------------|
| Priority | `target='user'` | Critical preferences, corrections | Permanent |
| Working | `target='memory'` | Session facts, debugging breadcrumbs | Permanent until removed |
| Project | `target='memory'` | Environment details, tool quirks | Remove when project ends |

## When to Save

Save proactively when:
- User corrects you or says "remember this"
- User shares a preference, habit, or personal detail
- You discover something about the environment
- You learn a convention or workflow specific to this setup

Do NOT save:
- Task progress or temporary TODO state
- Completed-work logs
- Raw data dumps
- Trivial/obvious information

## Memory Management

### List current memory
```
# Memory is shown at the start of each turn under "MEMORY (your personal notes)"
# and "USER PROFILE (who the user is)"
# No explicit "show" command needed — it's always visible
```

### Check memory capacity
Memory has a 2,200 character limit. Check fill percentage at the top of every turn. If approaching the limit, remove low-value entries.

### Prune old working notes
```
memory(action='remove', old_text='<outdated fact to remove>')
```

## Hermes-Native: No Scripts Required

Unlike the OpenClaw version which required `note.sh` and `~/.openclaw/notes.md`, the Hermes version uses the built-in `memory()` tool:
- No file I/O needed
- No shell scripts
- No sed/grep manipulation
- Memory is automatically injected into every turn

## Comparison

| Feature | OpenClaw Note | Hermes Note |
|---------|--------------|-------------|
| Storage | `~/.openclaw/notes.md` | Hermes memory system |
| Add note | `/note "text"` | `memory(action='add', ...)` |
| Show notes | `/note --show` | Always visible in context |
| Prune | `/note --prune` | `memory(action='remove', ...)` |
| Survives compaction | Yes | Yes |
| Dependencies | bash, sed, date | None (built-in) |

---

Built by [nerudek](https://github.com/nerudek). Support: [PayPal.me/nerudek](https://www.paypal.me/nerudek)
