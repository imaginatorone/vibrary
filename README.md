# Vibrary

> Vibecoding library for professional vibecoders.

Vibrary is a portable skills-first library for AI coding tools. It packages a large curated set of `SKILL.md` playbooks, a few opinionated behavioral plugins, and lightweight installers that put the same working rules into Claude Code, Codex, Antigravity, Gemini CLI, and generic local AI setups.

It exists for one simple reason: your agents should stop improvising from scratch when a sharper playbook already exists.

## At a Glance

| Area | What Vibrary provides |
|------|------------------------|
| Skill library | 1,833 vendored skills in `skills/` |
| Behavioral plugins | Bundled plugins in `plugins/`, including caveman and ponytail |
| Tool instructions | Ready-to-copy global instruction templates in `instructions/` |
| Installers | Native PowerShell and Bash scripts for Windows, macOS, and Linux |
| Project focus | `vibrary` / `vibrary.cmd` picker for repo-local skill sets |
| Offline use | Normal install is file copy only: no Node, git, npm, or internet |
| Local AI | Generic `local` target at `~/.vibrary/skills/` + `~/.vibrary/AGENTS.md` |

## Why This Is Useful

Most AI coding tools support instructions, skills, plugins, or some nearby version of that idea. Vibrary keeps those assets in one place and installs them into the paths each tool expects.

That means:

- the same skill library can follow you across tools;
- project repos can expose only the skills that matter for that repo;
- online tools can use the installed prompts and playbooks immediately;
- local/custom AI tools can read from `~/.vibrary/` without needing a bespoke integration;
- reinstalling or repairing the setup does not require downloading anything.

> [!NOTE]
> "Offline" means the library can be installed, repaired, and used as local files without fetching dependencies. Online AI tools still use their own online models. Local AI tools can point at the `local` target.

## Quick Start

### Windows

```powershell
.\Install.cmd
```

### macOS / Linux

```bash
bash bin/install.sh
```

### macOS first run from Finder

```bash
chmod +x Install.command Repair.command Uninstall.command vibrary
```

## Install Targets

Install everything everywhere:

```powershell
.\Install.cmd
```

```bash
bash bin/install.sh
```

Install selected tools:

| Target | Windows | macOS / Linux |
|--------|---------|---------------|
| Claude + Codex | `.\Install.cmd -Tool claude,codex` | `bash bin/install.sh --tool claude,codex` |
| Local/custom AI only | `.\Install.cmd -Tool local` | `bash bin/install.sh --tool local` |
| Telegram category only | `.\Install.cmd -Categories telegram` | `bash bin/install.sh --categories telegram` |
| Local Discord category | `.\Install.cmd -Tool local -Categories discord` | `bash bin/install.sh --tool local --categories discord` |

Available category manifests: `threejs`, `telegram`, `discord`, `gamedev`, or `all`.

## Where Files Go

| Tool target | Skills | Instructions |
|-------------|--------|--------------|
| `claude` | `~/.claude/skills/` | `~/.claude/CLAUDE.md` |
| `codex` | `~/.codex/skills/` | `~/.codex/AGENTS.md` |
| `antigravity` | `~/.agents/skills/` | `~/.gemini/AGENTS.md` |
| Gemini CLI / agy | `~/.gemini/antigravity-cli/skills/` | `~/.gemini/GEMINI.md` |
| `local` | `~/.vibrary/skills/` | `~/.vibrary/AGENTS.md` |

Install works even if the target AI tool is not installed yet. Vibrary writes to stable home-directory paths; the tool can discover or be pointed at the files later.

## Local AI Support

Use the `local` target for tools that do not have a dedicated Vibrary installer yet: LM Studio-style workflows, Ollama/llama.cpp wrappers, custom agent shells, editor extensions, experimental MCP clients, or anything that can read Markdown instructions, attached documents, or MCP-provided context.

```powershell
.\Install.cmd -Tool local
```

```bash
bash bin/install.sh --tool local
```

Then point the tool at:

- `~/.vibrary/AGENTS.md` for global behavior;
- `~/.vibrary/skills/` for available skills.

This keeps local AI support boring in the best way: plain files, predictable paths, no runtime service.

## Project Skill Picker

Global install gives a tool the full library. For an individual repo, use the project picker to keep the active skill set small and relevant.

| Action | Windows | macOS / Linux |
|--------|---------|---------------|
| Search | `.\vibrary.cmd search telegram` | `./vibrary search telegram` |
| Add skills | `.\vibrary.cmd add telegram-mini-app ui-ux-pro-max` | `./vibrary add telegram-mini-app ui-ux-pro-max` |
| List selected | `.\vibrary.cmd list` | `./vibrary list` |
| Remove skill | `.\vibrary.cmd remove ui-ux-pro-max` | `./vibrary remove ui-ux-pro-max` |
| Show docs | `.\vibrary.cmd doc` | `./vibrary doc` |

Target another project:

```powershell
.\vibrary.cmd -Path C:\proj add unity-developer
```

```bash
bash bin/project.sh --path ~/proj add unity-developer
```

The picker writes:

```text
<project>/.vibrary/selected.txt
<project>/AGENTS.md
<project>/.claude/CLAUDE.md
<project>/.agents/skills/<skill>/SKILL.md
<project>/.claude/skills/<skill>/SKILL.md
```

## Plugin Toggle

For Claude project plugins:

```powershell
.\vibrary.cmd plugin add caveman@caveman
.\vibrary.cmd plugin remove caveman@caveman
```

```bash
./vibrary plugin add caveman@caveman
./vibrary plugin remove caveman@caveman
```

This edits `<project>/.claude/settings.json`.

## Repair and Doctor

Repair re-copies managed skills, rewrites instruction files, and prints a health report.

| Task | Windows | macOS / Linux |
|------|---------|---------------|
| Repair all targets | `.\Repair.cmd` | `bash bin/repair.sh` |
| Repair Codex | `.\Repair.cmd -Tool codex` | `bash bin/repair.sh --tool codex` |
| Verify only | `.\Repair.cmd -VerifyOnly` | `bash bin/repair.sh --verify-only` |

## Uninstall

Uninstall removes only Vibrary-managed skill names from target `skills/` directories. Custom user skills are left alone.

| Task | Windows | macOS / Linux |
|------|---------|---------------|
| Remove Claude target | `.\Uninstall.cmd -Tool claude` | `bash bin/uninstall.sh --tool claude` |
| Remove one skill everywhere | `.\Uninstall.cmd -Skill threejs-shaders` | `bash bin/uninstall.sh --skill threejs-shaders` |
| Remove all Vibrary targets | `.\Uninstall.cmd -All` | `bash bin/uninstall.sh --all` |
| Keep instruction files | `.\Uninstall.cmd -All -KeepInstructions` | `bash bin/uninstall.sh --all --keep-instructions` |

Double-clicking `Uninstall.cmd` or `Uninstall.command` without arguments only prints usage.

## How Agents Use It

1. The AI tool reads its global instruction file.
2. The instruction file tells the agent to choose a matching skill before non-trivial work.
3. The agent opens only the relevant `SKILL.md`.
4. Project-local `AGENTS.md` or `CLAUDE.md` overrides global instructions.

## Repository Layout

```text
vibrary/
  bin/                 install, repair, uninstall, project picker scripts
  instructions/        global instruction templates
  manifests/           category lists and search index
  plugins/             vendored behavioral plugins
  skills/              vendored skill library
  vibrary              macOS/Linux project picker launcher
  vibrary.cmd          Windows project picker launcher
```

## Maintenance Notes

`skills/` and `plugins/` are vendored. Do not edit them during normal product work. Product changes usually belong in `bin/`, `instructions/`, `manifests/`, wrapper scripts, `.gitignore`, `.gitattributes`, or this README.

## Credits

Vibrary packages and organizes work from excellent upstream projects:

- [sickn33/antigravity-awesome-skills](https://github.com/sickn33/antigravity-awesome-skills) - the main skill library used in `skills/`.
- [juliusbrussee/caveman](https://github.com/juliusbrussee/caveman) - bundled caveman behavioral plugin.
- [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) - bundled ponytail behavioral plugin.

Third-party skills and plugins remain credited to their original authors and keep their own licenses, metadata, and documentation inside their directories.