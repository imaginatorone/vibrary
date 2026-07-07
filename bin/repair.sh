#!/usr/bin/env bash
# Vibrary - repair / doctor (macOS / Linux).
# Re-copies every skill (heals missing/corrupt) and rewrites instruction files, then reports.
#
#   ./repair.sh                 # heal all tools, then verify
#   ./repair.sh --tool codex    # heal one tool
#   ./repair.sh --verify-only   # report only, change nothing
set -euo pipefail

TOOL="all"; VERIFY_ONLY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="$2"; shift 2;;
    --verify-only) VERIFY_ONLY=1; shift;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"

if [ "$VERIFY_ONLY" -eq 0 ]; then
  "$HERE/install.sh" --tool "$TOOL" --categories all --force
  echo ""
fi

echo "== Doctor report =="
report() { # $1=label $2=path $3=isdir
  if [ -e "$2" ]; then
    if [ "$3" = "dir" ]; then
      cnt=$(find "$2" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
      printf "  OK  %-22s %s skills\n" "$1" "$cnt"
    else printf "  OK  %-22s present\n" "$1"; fi
  else printf "  --  %-22s missing\n" "$1"; fi
}
report "claude skills"       "$HOME/.claude/skills" dir
report "claude CLAUDE.md"    "$HOME/.claude/CLAUDE.md" file
report "codex skills"        "$HOME/.codex/skills" dir
report "codex AGENTS.md"     "$HOME/.codex/AGENTS.md" file
report "antigravity .agents" "$HOME/.agents/skills" dir
report "agy CLI skills"      "$HOME/.gemini/antigravity-cli/skills" dir
report "gemini AGENTS.md"    "$HOME/.gemini/AGENTS.md" file
report "gemini GEMINI.md"    "$HOME/.gemini/GEMINI.md" file
report "local skills"        "$HOME/.vibrary/skills" dir
report "local AGENTS.md"     "$HOME/.vibrary/AGENTS.md" file
libcnt=$(find "$ROOT/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
echo "  library: $libcnt skills available in Vibrary"
