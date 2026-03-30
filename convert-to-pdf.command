#!/bin/bash
# macOS drag-and-drop wrapper
# Double-click to run, or drag an .org/.md file onto this icon in Finder.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$SCRIPT_DIR/convert.sh" "$@"
