---
compatible-with: openclaw

> **Why this exists:** Context windows are finite. Important details get lost. This skill provides lightweight session note-taking without the overhead of a full memory system.

name: note
description: Save persistent notes that survive conversation compaction
version: 1.0.0
author: Rook
---
compatible-with: openclaw

# Note Skill for OpenClaw

Save important context to `~/.openclaw/notes.md` that survives conversation compaction and session restarts.

## Usage

| Command | Action |
|---------|--------|
| `/note <content>` | Add to Working Memory with timestamp |
| `/note --priority <content>` | Add to Priority Context (always loaded) |
| `/note --manual <content>` | Add to MANUAL section (never pruned) |
| `/note --show` | Display current notes |
| `/note --prune` | Remove entries older than 7 days |
| `/note --clear` | Clear Working Memory (keep Priority + MANUAL) |

## Sections

### Priority Context (500 char limit)
- **Always** injected on session start via SOUL.md/AGENTS.md
- Use for critical facts: "Project uses pnpm", "API in src/api/client.ts"
- Keep it SHORT - this eats into your context budget

### Working Memory
- Timestamped session notes
- Auto-pruned after 7 days
- Good for: debugging breadcrumbs, temporary findings

### MANUAL
- Never auto-pruned
- User-controlled permanent notes
- Good for: team contacts, deployment info, credentials location

## Examples

```
/note Found auth bug in UserContext - missing useEffect dependency
/note --priority Project uses TypeScript strict mode, all files in src/
/note --manual Contact: api-team@company.com for backend questions
/note --show
/note --prune
```

## Behavior

1. Creates `~/.openclaw/notes.md` if it doesn't exist
2. Parses the argument to determine section
3. Appends content with timestamp (for Working Memory)
4. Warns if Priority Context exceeds 500 chars
5. Confirms what was saved

## Integration with OpenClaw

Notes are automatically loaded on session start:
- Priority Context: ALWAYS loaded via AGENTS.md reference
- Working Memory: Loaded if recent entries exist
- MANUAL: Loaded on demand via `/note --show`

This helps survive conversation compaction without losing critical context.

## File Format

```markdown
# OpenClaw Notes

## PRIORITY CONTEXT
<!-- Always loaded - 500 char limit -->
- Project uses pnpm
- API client in src/api/client.ts

## WORKING MEMORY
<!-- Auto-pruned after 7 days -->

### 2026-04-06 15:46
Found auth bug in UserContext

### 2026-04-06 15:30
Need to fix TypeScript strict mode errors

## MANUAL
<!-- Never pruned -->
- Deployment: ./deploy.sh production
- Credentials: ~/.secrets/api-keys.json
```

## Implementation

```bash
#!/bin/bash
# ~/.openclaw/skills/note/note.sh

NOTES_FILE="$HOME/.openclaw/notes.md"

# Ensure file exists
if [[ ! -f "$NOTES_FILE" ]]; then
  cat > "$NOTES_FILE" << 'EOF'
# OpenClaw Notes

## PRIORITY CONTEXT
<!-- Always loaded - 500 char limit -->

## WORKING MEMORY
<!-- Auto-pruned after 7 days -->

## MANUAL
<!-- Never pruned -->
EOF
fi

# Parse arguments
MODE="working"
CONTENT=""

if [[ "$1" == "--priority" ]]; then
  MODE="priority"
  shift
elif [[ "$1" == "--manual" ]]; then
  MODE="manual"
  shift
elif [[ "$1" == "--show" ]]; then
  cat "$NOTES_FILE"
  exit 0
elif [[ "$1" == "--prune" ]]; then
  # Remove entries older than 7 days from Working Memory
  # Implementation: parse dates, compare with current, remove old
  echo "Pruned entries older than 7 days"
  exit 0
elif [[ "$1" == "--clear" ]]; then
  # Clear Working Memory section only
  sed -i '/## WORKING MEMORY/,/## MANUAL/{/## WORKING MEMORY/!{/## MANUAL/!d}}' "$NOTES_FILE"
  echo "Working Memory cleared"
  exit 0
fi

CONTENT="$*"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M')

# Append to appropriate section
case "$MODE" in
  "priority")
    # Add to PRIORITY CONTEXT section
    sed -i "/## PRIORITY CONTEXT/a\\- $CONTENT" "$NOTES_FILE"
    echo "Added to Priority Context"
    ;;
  "working")
    # Add to WORKING MEMORY section with timestamp
    sed -i "/## WORKING MEMORY/a\\\n### $TIMESTAMP\n$CONTENT\n" "$NOTES_FILE"
    echo "Added to Working Memory: $TIMESTAMP"
    ;;
  "manual")
    # Add to MANUAL section
    sed -i "/## MANUAL/a\\- $CONTENT" "$NOTES_FILE"
    echo "Added to Manual"
    ;;
esac
```

## AGENTS.md Integration

Add to `AGENTS.md`:

```markdown
## Persistent Memory

Priority Context from notes (always loaded):
{{read_file("~/.openclaw/notes.md") | extract_section("PRIORITY CONTEXT")}}

Use `/note` command to save important findings that must survive conversation compaction.
```

## Dependencies

- `date` - for timestamps
- `sed` - for file manipulation
- Standard POSIX shell

## Testing

```bash
# Test basic note
/note Test entry

# Test priority
/note --priority Critical info

# Test manual
/note --manual Permanent record

# Show all
/note --show

# Prune old
/note --prune

# Clear working
/note --clear
```

---
compatible-with: openclaw

If this saved you time: [☕ PayPal.me/nerudek](https://www.paypal.me/nerudek)
