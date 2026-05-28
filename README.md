# Persistent Agent Memory

> **Structured, persistent note-taking for AI agents.** Save critical facts, preferences, and discoveries that survive conversation compaction and session restarts — no database, no external service, just lightweight file-based memory.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.1.0-green.svg)](package.json)

---

## Why This Exists

AI agent conversations are bounded by context windows. When a conversation is compacted or a session ends, valuable context — user preferences, project conventions, debugging breadcrumbs — is lost forever. This skill provides a structured memory system so agents remember what matters across sessions.

The lightweight approach uses a simple markdown file with tiered sections. No databases, no vector stores, no API calls. Just a file that both humans and agents can read and write.

---

## How It Works

```mermaid
flowchart TB
    subgraph Agent["Agent Workflow"]
        A["Agent receives<br/>user request"]
        D["Agent discovers<br/>important fact"]
    end

    subgraph Memory["Memory System"]
        PC["Priority Context<br/>Always loaded<br/>500 char limit"]
        WM["Working Memory<br/>Timestamped entries<br/>Auto-pruned (7 days)"]
        MN["Manual Section<br/>Permanent entries<br/>Never pruned"]
    end

    subgraph Persistence["Persistence Layer"]
        FILE["~/.openclaw/notes.md"]
    end

    A -->|"Load session start"| PC
    PC -->|"Inject into context"| A
    D -->|"Save critical fact"| PC
    D -->|"Save temporary info"| WM
    D -->|"Save permanent note"| MN
    PC --> FILE
    WM --> FILE
    MN --> FILE
```

---

## Memory Sections

The system uses three tiered sections in a single markdown file:

### 1. Priority Context (500 char limit)

**Always injected** at session start. Use for:
- Critical facts: "Project uses pnpm, never npm"
- Environment details: "API lives at localhost:3000"
- User preferences: "Prefers Polish language responses"
- Active constraints: "Auth token expires in 24 hours"

**Keep it short** — every character eats into the context budget.

### 2. Working Memory

**Timestamped session notes** that auto-prune after 7 days. Use for:
- Debugging breadcrumbs: "Found auth bug in UserContext"
- Temporary findings: "Build error on line 42 — fixed by adding dep"
- Progress markers: "Migrated 3 of 8 API endpoints"

Auto-pruning prevents stale information from accumulating.

### 3. Manual Section

**Never auto-pruned.** User-controlled permanent notes. Use for:
- Team contacts: "Backend: api-team@company.com"
- Deployment info: "Deploy via ./deploy.sh production"
- Credentials location: "Secrets in ~/.secrets/api-keys.json"
- Documentation references: "See internal wiki for API guidelines"

---

## Usage

```mermaid
flowchart LR
    subgraph Commands["Available Commands"]
        ADD["/note &lt;content&gt;<br/>Working Memory"]
        PRIO["/note --priority &lt;content&gt;<br/>Priority Context"]
        MAN["/note --manual &lt;content&gt;<br/>Manual Section"]
        SHOW["/note --show<br/>Display All"]
        PRUNE["/note --prune<br/>Remove Old Entries"]
        CLEAR["/note --clear<br/>Clear Working Memory"]
    end

    ADD --> TIMESTAMP["Added with<br/>timestamp"]
    PRIO --> CHARWARN["Warns if > 500 chars"]
    MAN --> PERM["Saved permanently"]
    SHOW --> DISPLAY["Prints full notes file"]
    PRUNE --> AGED["Removes entries<br/>older than 7 days"]
    CLEAR --> KEEP["Keeps Priority + Manual"]
```

### Save a note to Working Memory

```
/note Found auth bug in UserContext - missing useEffect dependency
```

Adds a timestamped entry to the Working Memory section.

### Save a priority fact

```
/note --priority Project uses TypeScript strict mode, all files in src/
```

Adds to Priority Context (always loaded on session start).

### Save a permanent entry

```
/note --manual Contact: api-team@company.com for backend questions
```

Adds to Manual section — never auto-pruned.

### View all notes

```
/note --show
```

Displays the full notes file with all three sections.

### Prune old entries

```
/note --prune
```

Removes Working Memory entries older than 7 days. Priority Context and Manual sections are untouched.

### Clear Working Memory

```
/note --clear
```

Clears the entire Working Memory section while preserving Priority Context and Manual entries.

---

## File Format

The underlying notes file (`~/.openclaw/notes.md`) has a clean, human-readable structure:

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

---

## Integration Guide

### Session Start

On every session start:
1. Priority Context is automatically loaded and injected into context
2. Working Memory is loaded if recent entries exist (shown on demand)
3. Manual section is available via `--show`

### During Session

Use `/note` commands to save facts as they're discovered:
- User gives a correction → save to Priority Context
- You find a quirk in the codebase → save to Working Memory
- User shares permanent preference → save to Manual section

### Session End / Compaction

When a conversation is compacted:
- Priority Context survives compaction (re-injected next session)
- Working Memory entries survive if less than 7 days old
- Manual section persists indefinitely

---

## Implementation

The skill is implemented as a lightweight bash script. On first run it creates the notes file with proper section headers. Subsequent operations parse arguments to determine which section to modify and append the content with appropriate formatting.

### Key Design Decisions

- **Single file**: All memory in one location — simple to back up, inspect, or edit
- **Plain markdown**: Human-readable and diffable in version control
- **Timestamped entries**: Working Memory entries carry dates for auto-pruning
- **Section-based tiers**: Different persistence behaviors for different use cases
- **No external dependencies**: Uses only standard POSIX tools (bash, date, sed)

---

## Comparison

| Feature | This System | Full Vector DB | Simple Scratchpad |
|---------|-------------|----------------|--------------------|
| Persistence across sessions | ✅ Yes | ✅ Yes | ❌ No |
| Tiered memory sections | ✅ 3 tiers | ✅ Unlimited | ❌ Flat |
| Auto-pruning | ✅ 7 days | ✅ Configurable | ❌ N/A |
| Human-readable format | ✅ Markdown | ❌ Binary/embeddings | ✅ Plain text |
| No external dependencies | ✅ POSIX only | ❌ DB required | ✅ POSIX only |
| Setup time | Instant | Hours-days | Instant |

---

## Roadmap

- [ ] Search and filter within notes
- [ ] Tag-based organization
- [ ] Import/export to JSON
- [ ] Optional expiration dates for individual entries
- [ ] Git integration for note version history

---

## License

MIT — See [LICENSE](LICENSE) for details.

Built by [nerudek](https://github.com/nerudek). If this saved you time, [buy me a coffee](https://www.paypal.me/nerudek).
