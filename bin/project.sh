#!/usr/bin/env bash
# Vibrary - per-project skill picker (macOS / Linux).
# Add a SMALL curated set of skills/plugins to one project so the AI stays focused (no token
# overload). Generates a detailed AGENTS.md + .claude/CLAUDE.md for any AI tool.
# Run from inside your project folder, or pass --path <dir>.
#
#   project.sh search <query>           # search 1800+ skills by name/description
#   project.sh add <skill> [skill...]   # copy skill(s) into this project + regen docs
#   project.sh remove <skill> [...]     # remove skill(s) + regen docs
#   project.sh list                     # show selected skills
#   project.sh plugin add|remove <name> # enable/disable a Claude plugin for this project
#   project.sh edit <skill>             # print editable path of a project skill
#   project.sh doc                      # (re)generate AGENTS.md + .claude/CLAUDE.md
#   project.sh init                     # scaffold .vibrary/, .claude/skills, .agents/skills
set -euo pipefail

PROJ="$PWD"
ARGS=()
while [ $# -gt 0 ]; do case "$1" in --path) PROJ="$2"; shift 2;; *) ARGS+=("$1"); shift;; esac; done
set -- "${ARGS[@]:-}"
CMD="${1:-help}"; [ $# -gt 0 ] && shift || true

HERE="$(cd "$(dirname "$0")" && pwd)"
SBROOT="$(cd "$HERE/.." && pwd)"
LIB="$SBROOT/skills"; INDEX="$SBROOT/manifests/index.tsv"
mkdir -p "$PROJ"; PROJ="$(cd "$PROJ" && pwd)"
SBDIR="$PROJ/.vibrary"; SEL="$SBDIR/selected.txt"
CDIR="$PROJ/.claude/skills"; ADIR="$PROJ/.agents/skills"

ensure_init(){
  mkdir -p "$SBDIR" "$CDIR" "$ADIR"
  [ -f "$SEL" ] || : > "$SEL"
}
get_selected(){ [ -f "$SEL" ] && grep -v '^[[:space:]]*$' "$SEL" || true; }
desc(){ awk -F'\t' -v n="$1" '$1==n{print $3; exit}' "$INDEX" 2>/dev/null || true; }

cmd_search(){
  [ $# -gt 0 ] || { echo "usage: vibrary search <query>"; return; }
  local out; out="$(cat "$INDEX")"
  for term in "$@"; do out="$(printf '%s\n' "$out" | grep -i -- "$term" || true)"; done
  [ -n "$out" ] || { echo "no matches for: $*"; return; }
  printf '%s\n' "$out" | head -80 | awk -F'\t' '{printf "%-40s %s\n",$1,substr($3,1,90)}'
  local c; c="$(printf '%s\n' "$out" | grep -c . || true)"; [ "$c" -gt 80 ] && echo "... ($c total; refine query)" || true
}

regen_doc(){
  ensure_init
  local name; name="$(basename "$PROJ")"; local sel; sel="$(get_selected)"
  { echo "# $name - project skills (curated by Vibrary)"; echo
    echo "**Use these skills proactively.** For any matching task, open the skill's SKILL.md and"
    echo "follow it instead of improvising. Only the skills below are installed here (to keep the AI"
    echo "focused and token-light); the full library lives in Vibrary."; echo
    if [ -n "$sel" ]; then
      echo "## Skills in this project"
      while IFS= read -r n; do [ -z "$n" ] && continue
        echo "- **$n** - $(desc "$n")"
        echo "  - path: \`.agents/skills/$n/SKILL.md\` (Codex/Antigravity) - \`.claude/skills/$n/SKILL.md\` (Claude)"
      done <<< "$sel"
    else echo "_No skills selected yet. Add with: \`vibrary add <skill>\`._"; fi
    echo; echo "## Defaults"
    echo "- Anti-slop UI (Taste), minimal diff (ponytail), terse prose (caveman)."
    echo "- Do it properly and beautifully - not the first templated output."
  } > "$PROJ/AGENTS.md"
  mkdir -p "$PROJ/.claude"; cp "$PROJ/AGENTS.md" "$PROJ/.claude/CLAUDE.md"
  local count; count="$(printf '%s\n' "$sel" | awk 'NF{n++} END{print n+0}')"
  echo "docs regenerated: AGENTS.md + .claude/CLAUDE.md ($count skills)"
}

cmd_add(){
  [ $# -gt 0 ] || { echo "usage: vibrary add <skill> [skill...]"; return; }
  ensure_init
  for n in "$@"; do
    if [ ! -d "$LIB/$n" ]; then echo "no skill '$n' (try: vibrary search $n)" >&2; continue; fi
    rm -rf "$CDIR/$n" "$ADIR/$n"; cp -r "$LIB/$n" "$CDIR/$n"; cp -r "$LIB/$n" "$ADIR/$n"
    grep -qxF "$n" "$SEL" || echo "$n" >> "$SEL"; echo "+ $n"
  done
  sort -u -o "$SEL" "$SEL"; regen_doc
}

cmd_remove(){
  [ $# -gt 0 ] || { echo "usage: vibrary remove <skill> [skill...]"; return; }
  ensure_init
  for n in "$@"; do rm -rf "$CDIR/$n" "$ADIR/$n"; grep -vxF "$n" "$SEL" > "$SEL.tmp" 2>/dev/null || true; mv -f "$SEL.tmp" "$SEL" 2>/dev/null || true; echo "- $n"; done
  regen_doc
}

cmd_list(){
  local sel; sel="$(get_selected)"
  [ -n "$sel" ] || { echo "no skills selected. Add with: vibrary add <skill>"; return; }
  echo "Selected skills ($(printf '%s\n' "$sel" | grep -c .)):"
  while IFS= read -r n; do [ -z "$n" ] && continue; printf "  %-38s %s\n" "$n" "$(desc "$n" | cut -c1-80)"; done <<< "$sel"
}

cmd_edit(){ for n in "$@"; do p="$CDIR/$n/SKILL.md"; [ -f "$p" ] && echo "$p" || echo "not in project: $n (add it first)" >&2; done; }

cmd_plugin(){
  [ $# -ge 2 ] || { echo "usage: project plugin add|remove <plugin@marketplace>"; return; }
  local op="$1" name="$2" f="$PROJ/.claude/settings.json"; mkdir -p "$PROJ/.claude"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$f" "$op" "$name" <<'PY'
import json,sys,os
f,op,name=sys.argv[1],sys.argv[2],sys.argv[3]
d=json.load(open(f,encoding="utf-8")) if os.path.isfile(f) else {}
ep=d.setdefault("enabledPlugins",{})
if op=="add": ep[name]=True; print("plugin enabled:",name)
elif op=="remove": ep.pop(name,None); print("plugin removed:",name)
else: print("unknown op",op); sys.exit(1)
json.dump(d,open(f,"w",encoding="utf-8"),indent=2,ensure_ascii=False)
PY
    return
  fi
  # ponytail: fallback only owns enabledPlugins; use python3 if settings.json has other keys.
  if [ -s "$f" ]; then echo "python3 required to preserve existing $f" >&2; return 1; fi
  if [ "$op" = "add" ]; then
    printf '{\n  "enabledPlugins": {\n    "%s": true\n  }\n}\n' "$name" > "$f"
    echo "plugin enabled: $name"
  elif [ "$op" = "remove" ]; then
    printf '{\n  "enabledPlugins": {}\n}\n' > "$f"
    echo "plugin removed: $name"
  else echo "unknown op $op"; return 1; fi
}

case "$CMD" in
  search) cmd_search "$@";;
  add) cmd_add "$@";;
  remove|rm) cmd_remove "$@";;
  list|ls) cmd_list;;
  edit) cmd_edit "$@";;
  plugin) cmd_plugin "$@";;
  doc|gen) regen_doc;;
  init) ensure_init; regen_doc; echo "initialized .vibrary in $PROJ";;
  *) grep '^#' "$0" | sed 's/^# \{0,1\}//';;
esac
