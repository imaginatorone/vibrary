#!/usr/bin/env bash
# Vibrary - installer (macOS / Linux / any POSIX bash).
# Copies skills + writes global "skills-first" instruction files for AI coding tools.
# Works on a bare OS (no AI tool installed): targets standard home paths. No Node/git needed.
#
#   ./install.sh                              # all tools, full library
#   ./install.sh --tool claude,codex          # only those tools
#   ./install.sh --tool local                 # generic local/custom AI target
#   ./install.sh --categories threejs,telegram
set -euo pipefail

TOOL="all"; CATS="all"
while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="$2"; shift 2;;
    --categories) CATS="$2"; shift 2;;
    --force) shift;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS="$ROOT/skills"; MANIF="$ROOT/manifests"; INSTR="$ROOT/instructions"; BDIR="$ROOT/backups"
[ -d "$SKILLS" ] || { echo "skills/ not found next to bin/ - run from inside Vibrary folder." >&2; exit 1; }

NAMES="$(mktemp)"; trap 'rm -f "$NAMES"' EXIT
if [ "$CATS" = "all" ]; then
  ( cd "$SKILLS" && for d in */; do printf '%s\n' "${d%/}"; done ) > "$NAMES"
else
  IFS=',' read -ra CS <<< "$CATS"
  for c in "${CS[@]}"; do
    c="$(echo "$c" | tr -d '[:space:]')"; [ -z "$c" ] && continue
    if [ -f "$MANIF/$c.txt" ]; then grep -v '^[[:space:]]*$' "$MANIF/$c.txt"; else echo "no manifest '$c'" >&2; fi
  done | sort -u > "$NAMES"
fi

resolve_tools() { if [ "$TOOL" = "all" ]; then echo "claude codex antigravity local"; else echo "$TOOL" | tr ',' ' '; fi; }

backup_file() { [ -f "$1" ] && { mkdir -p "$BDIR"; cp "$1" "$BDIR/$(basename "$1").$(date +%Y%m%d-%H%M%S).bak"; }; return 0; }

install_skills() { # $1=destdir ; reads NAMES
  local dest="$1" n=0 s
  mkdir -p "$dest"
  while IFS= read -r s; do
    [ -z "$s" ] && continue
    if [ -d "$SKILLS/$s" ]; then rm -rf "$dest/$s"; cp -r "$SKILLS/$s" "$dest/$s"; n=$((n+1)); fi
  done < "$NAMES"
  echo "$n"
}

write_instruction() { # $1=srcname $2=destpath
  mkdir -p "$(dirname "$2")"; backup_file "$2"; cp "$INSTR/$1" "$2"
}

echo "== Vibrary - install =="
echo "tools: $(resolve_tools | tr ' ' ',')  |  categories: $CATS  |  skills: $(grep -c . "$NAMES")"

for t in $(resolve_tools); do
  case "$t" in
    claude)
      c="$(install_skills "$HOME/.claude/skills")"
      write_instruction claude-CLAUDE.md "$HOME/.claude/CLAUDE.md"
      echo "  [claude]      $c skills -> ~/.claude/skills  + CLAUDE.md" ;;
    codex)
      c="$(install_skills "$HOME/.codex/skills")"
      write_instruction codex-AGENTS.md "$HOME/.codex/AGENTS.md"
      echo "  [codex]       $c skills -> ~/.codex/skills  + AGENTS.md" ;;
    antigravity)
      c1="$(install_skills "$HOME/.agents/skills")"
      c2="$(install_skills "$HOME/.gemini/antigravity-cli/skills")"
      write_instruction gemini-AGENTS.md "$HOME/.gemini/AGENTS.md"
      write_instruction gemini-GEMINI.md "$HOME/.gemini/GEMINI.md"
      echo "  [antigravity] $c1 -> ~/.agents/skills ; $c2 -> agy CLI  + GEMINI.md/AGENTS.md" ;;
    local)
      c="$(install_skills "$HOME/.vibrary/skills")"
      write_instruction local-AGENTS.md "$HOME/.vibrary/AGENTS.md"
      echo "  [local]       $c skills -> ~/.vibrary/skills  + AGENTS.md" ;;
    *) echo "  unknown tool: $t" >&2 ;;
  esac
done
echo "Done. Restart your AI tools to pick up new skills + instructions."
