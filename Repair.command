#!/usr/bin/env bash
# Vibrary - one-click repair/heal (macOS/Linux).
# First time on macOS you may need: chmod +x Repair.command
DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$DIR/bin/repair.sh" "$@"
