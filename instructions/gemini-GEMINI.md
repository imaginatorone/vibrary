# Global rules - Vibrary skills-first library

Gemini CLI reads this file but not `AGENTS.md`, so the directive lives here too. Antigravity reads both; this file wins on conflict.

This machine has a curated skill library installed by Vibrary. Use it. For any non-trivial task, first check whether an installed skill covers the work and invoke that skill instead of improvising. The agent auto-discovers skills and loads only the one it needs, so this does not bloat context.

## Where skills live

- Antigravity global: `~/.agents/skills/`.
- agy CLI: `~/.gemini/antigravity-cli/skills/`.

## Task to skill routing

- Frontend / UI / redesign: `design-taste-frontend`, `ui-ux-pro-max`, `ui-styling`, `design`.
- Branding / banners / slides: `brand`, `banner-design`, `design-system`, `slides`.
- Backend: `full-stack-developer`, `typescript-javascript`, `systems-programming`, `python-pro`.
- Security review: `security-engineer`, `security-developer`.
- Agents / MCP / LLM apps: `agent-architect`, `llm-application-developer`.

## Behavioral defaults

- Taste / anti-slop: avoid generic templated UI; use real design direction, dark mode, proper interaction states, and responsive layouts.
- Minimal and correct: smallest change that works, no unrequested abstractions, native platform features before libraries.

Project-level rules override this file where they conflict.