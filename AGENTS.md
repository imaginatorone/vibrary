# Vibrary Project Instructions

Vibrary is a portable skills-first library for AI coding tools.

## Edit scope

- Treat `skills/` and `plugins/` as vendored content unless the task explicitly targets a specific skill or plugin.
- Product work normally belongs in `bin/`, `instructions/`, `manifests/`, wrapper scripts, and `README.md`.
- Keep installers dependency-light: install, repair, and uninstall must work with native PowerShell on Windows and Bash on macOS/Linux.
- Preserve offline install behavior. Do not add Node, git, or internet requirements for normal install.

## Validation

- PowerShell: parse scripts with the PowerShell parser before finishing.
- Bash: run `bash -n` on `bin/*.sh` and `*.command` when Bash is available.
- Project picker state lives in `.vibrary/selected.txt`.