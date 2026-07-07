# Local AI instructions - Vibrary skills-first library

This machine has a local Vibrary skill library installed at `~/.vibrary/skills/`.
Use it. For any non-trivial task, first check whether an installed skill covers the work and read that skill's `SKILL.md` before implementing.

## Rule: skills-first

- Before design, frontend, backend, security, data, DevOps, docs, or review work, identify the matching skill and open its `SKILL.md`.
- Prefer the most specific skill. Chain skills when a task spans areas.
- If unsure a skill exists, search/list `~/.vibrary/skills/` first instead of guessing.

## Where skills live

- Local Vibrary skills: `~/.vibrary/skills/<skill>/SKILL.md`.
- Project-local skills, when present: `.agents/skills/<skill>/SKILL.md` or `.claude/skills/<skill>/SKILL.md`.

## Behavioral defaults

- Keep changes small, direct, and easy to verify.
- Prefer native platform features over adding dependencies.
- Do not edit vendored skill/plugin content unless the task explicitly targets it.
- Project-level `AGENTS.md` or `CLAUDE.md` overrides this file where it conflicts.