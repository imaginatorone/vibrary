# Global instructions (Codex) - Vibrary skills-first library

This machine has a curated skill and plugin library installed by Vibrary. Use it. For any non-trivial task, first check whether an installed skill covers the work and invoke that skill instead of working from general knowledge alone.

## Rule: skills-first

- Before design, frontend, backend, security, data, DevOps, docs, or review work, identify the matching skill and open its `SKILL.md`.
- Prefer the most specific skill. Chain skills when a task spans areas.
- If unsure a skill exists, search/list skills first instead of guessing.

## Where skills live

- Codex: `~/.codex/skills/`.
- Shared library: `~/.agents/skills/`.
- Project-local skills, when present: `.agents/skills/<skill>/SKILL.md`.

## Task to skill routing

| Task | Skill(s) |
|------|----------|
| Frontend / UI / CSS / layout / redesign | `design-taste-frontend`, `ui-ux-pro-max`, `ui-styling`, `agyb-web-designer` |
| Backend / app logic | `agyb-full-stack-developer`, `agyb-typescript-javascript`, `agyb-systems-programming`, `agyb-python-pro` |
| Security review / audit | `agyb-security-engineer`, `agyb-security-developer` |
| Agents / MCP / LLM apps | `agyb-agent-architect`, `agyb-llm-application-developer` |

## Behavioral defaults

- Taste / anti-slop: avoid generic templated UI; use real design direction, dark-mode support, proper states, and responsive layouts.
- ponytail: smallest correct change, no unrequested abstractions, native platform features before libraries.
- caveman: terse prose when appropriate, never terse in code, commits, or security-critical explanation.

Project-level `AGENTS.md` overrides this file where it conflicts.