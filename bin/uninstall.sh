#!/usr/bin/env bash
# Vibrary - uninstaller (macOS / Linux).
# Removes ONLY skills Vibrary manages (names present in skills/) - never your own custom skills.
#
#   ./uninstall.sh --tool claude            # remove Vibrary skills + CLAUDE.md for Claude
#   ./uninstall.sh --skill threejs-shaders  # remove one skill from every tool
#   ./uninstall.sh --all                    # remove everything Vibrary installed, all tools
#   ./uninstall.sh --all --keep-instructions
set -euo pipefail

TOOL=""; SKILL=""; ALL=0; KEEP=0
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="$2"; shift 2;;
    --skill) SKILL="$2"; shift 2;;
    --all) ALL=1; shift;;
    --keep-instructions) KEEP=1; shift;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS="$ROOT/skills"

if [ "$ALL" -eq 0 ] && [ -z "$TOOL" ] && [ -z "$SKILL" ]; then
  echo "Nothing selected. Use --tool, --skill, or --all. (-h for help)"; exit 1
fi

is_managed() { [ -d "$SKILLS/$1" ]; }

dirs_for() { # $1=tool -> space-separated skill dirs
  case "$1" in
    claude) echo "$HOME/.claude/skills";;
    codex) echo "$HOME/.codex/skills";;
    antigravity) echo "$HOME/.agents/skills $HOME/.gemini/antigravity-cli/skills";;
    local) echo "$HOME/.vibrary/skills";;
  esac
}
instr_for() { # $1=tool -> space-separated instruction files
  case "$1" in
    claude) echo "$HOME/.claude/CLAUDE.md";;
    codex) echo "$HOME/.codex/AGENTS.md";;
    antigravity) echo "$HOME/.gemini/AGENTS.md $HOME/.gemini/GEMINI.md";;
    local) echo "$HOME/.vibrary/AGENTS.md";;
  esac
}

# single-skill removal across all tools
if [ -n "$SKILL" ]; then
  n=0
  for t in claude codex antigravity local; do
    for d in $(dirs_for "$t"); do
      if [ -d "$d/$SKILL" ]; then rm -rf "$d/$SKILL"; n=$((n+1)); fi
    done
  done
  echo "Removed skill '$SKILL' from $n location(s)."; exit 0
fi

if [ "$ALL" -eq 1 ] || [ "$TOOL" = "all" ]; then TOOLS="claude codex antigravity local"; else TOOLS="$(echo "$TOOL" | tr ',' ' ')"; fi

for t in $TOOLS; do
  n=0
  for d in $(dirs_for "$t"); do
    [ -d "$d" ] || continue
    for path in "$d"/*/; do
      [ -d "$path" ] || continue
      name="$(basename "$path")"
      if is_managed "$name"; then rm -rf "$path"; n=$((n+1)); fi
    done
  done
  echo "  [$t] removed $n Vibrary skills"
  if [ "$KEEP" -eq 0 ]; then
    for f in $(instr_for "$t"); do [ -f "$f" ] && { rm -f "$f"; echo "        removed $(basename "$f")"; }; done
  fi
done
echo "Uninstall done. Your own (non-Vibrary) skills were left untouched."
