# Global instructions - Vibrary skills-first library

This machine has a curated skill and plugin library installed by Vibrary. Use it. For any non-trivial task, first check whether an installed skill covers the work and invoke that skill instead of improvising.

## Rule: skills-first

- Before design, frontend, backend, security, data, DevOps, docs, or review work, identify the matching skill and open its `SKILL.md`.
- Prefer the most specific skill. Chain skills when a task spans areas.
- If unsure a skill exists, search/list skills first instead of guessing.

## Where skills live

- Claude Code: `~/.claude/skills/`.
- Codex: `~/.codex/skills/`.
- Antigravity: `~/.agents/skills/` and `~/.gemini/antigravity-cli/skills/`.
- Project-local skills, when present: `.claude/skills/<skill>/SKILL.md` and `.agents/skills/<skill>/SKILL.md`.

## Task to skill routing

| Task | Skill(s) |
|------|----------|
| Frontend / UI / CSS / layout / redesign | `design-taste-frontend`, `ui-ux-pro-max`, `ui-styling`, `design` |
| Branding / identity / banners / slides | `brand`, `banner-design`, `design-system`, `slides` |
| Backend / app logic | `full-stack-developer`, `typescript-javascript`, `systems-programming`, `python-pro` |
| Security review / audit | `security-engineer`, `security-developer` |
| DevOps / deploy / infra | DevOps and cloud skills |
| Agents / MCP / LLM apps | `agent-architect`, `llm-application-developer` |

## Behavioral defaults

- Taste / anti-slop: avoid generic templated UI; use real design direction, dark-mode support, proper states, and responsive layouts.
- ponytail: smallest correct change, no unrequested abstractions, native platform features before libraries.
- caveman: terse prose when appropriate, never terse in code, commits, or security-critical explanation.

Project-level `CLAUDE.md` or `AGENTS.md` overrides this file where it conflicts.