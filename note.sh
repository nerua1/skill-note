#!/bin/bash
# Note skill - persistent memory
NOTES_FILE="$HOME/.openclaw/notes.md"

# Init file
if [[ ! -f "$NOTES_FILE" ]]; then
cat > "$NOTES_FILE" << 'EOFFILE'
# OpenClaw Notes

## PRIORITY CONTEXT

## WORKING MEMORY

## MANUAL
EOFFILE
fi

MODE="working"
[[ "$1" == "--priority" ]] && MODE="priority" && shift
[[ "$1" == "--manual" ]] && MODE="manual" && shift
[[ "$1" == "--show" ]] && cat "$NOTES_FILE" && exit 0

CONTENT="$*"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M')

case "$MODE" in
  "priority") echo "- $CONTENT" >> "$NOTES_FILE" ; echo "Added to Priority" ;;
  "working") echo -e "\n### $TIMESTAMP\n$CONTENT" >> "$NOTES_FILE" ; echo "Added: $TIMESTAMP" ;;
  "manual") echo "- $CONTENT" >> "$NOTES_FILE" ; echo "Added to Manual" ;;
esac
