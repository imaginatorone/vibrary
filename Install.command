#!/usr/bin/env bash
# Vibrary - one-click install (macOS: double-click; Linux: run in terminal).
# First time on macOS you may need: chmod +x Install.command
DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$DIR/bin/install.sh" "$@"
