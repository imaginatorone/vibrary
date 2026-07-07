# Global rules - Vibrary skills-first library

This machine has a curated skill library installed by Vibrary. Use it. For any non-trivial task, first check whether an installed skill covers the work and invoke that skill instead of improvising.

## Rule: skills-first

- Antigravity auto-discovers skills and loads the one it needs when it needs it.
- Actively pick the matching skill for design, frontend, backend, security, DevOps, docs, or review work.
- Chain skills when a task spans areas.

## Where skills live

- Antigravity global: `~/.agents/skills/`.
- agy CLI: `~/.gemini/antigravity-cli/skills/`.

## Task to skill routing

| Task | Skill(s) |
|------|----------|
| Frontend / UI / CSS / layout / redesign | `design-taste-frontend`, `ui-ux-pro-max`, `ui-styling`, `design` |
| Branding / banners / slides | `brand`, `banner-design`, `design-system`, `slides` |
| Backend / app logic | `full-stack-developer`, `typescript-javascript`, `systems-programming`, `python-pro` |
| Security review / audit | `security-engineer`, `security-developer` |
| Agents / MCP / LLM apps | `agent-architect`, `llm-application-developer` |

## Behavioral defaults

- Taste / anti-slop: avoid generic templated UI; use real design direction, dark-mode support, proper states, and responsive layouts.
- Minimal and correct: smallest change that works, no unrequested abstractions, native platform features before libraries.

Project-level `AGENTS.md` overrides this file where it conflicts.