#!/usr/bin/env bash
# Vibrary - uninstall (macOS/Linux). No args = shows usage (safe).
# To remove, pass args, e.g.:  ./Uninstall.command --all   or   --tool codex
# First time on macOS you may need: chmod +x Uninstall.command
DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$DIR/bin/uninstall.sh" "$@"
