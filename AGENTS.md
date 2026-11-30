# Agent Development Guide

## Directory Structure

- Installers & cleanup: `setup.sh`, `packages.sh`, `cleanup.sh` (do not run until requested)
- Shared shell helpers & `dev` parsers/templates: `lib/`
    - `dev` is a project development script runner.
      It executes a repo's `./dev` script and integrates with neovim's quickfix lists.
- Executable CLI scripts (`~/.local/bin`): `bin/`, `bin/macos/`, `bin/linux/`
- Cross-platform configs: `config/`
- Shell profiles: `shell/`
- Global AI agents configuration: `ai/`
- SSH/Git identity & signing scripts: `identity/`
- Linux desktop stack: `linux/`
- Bundled fonts: `fonts/`

## Rules

- `ai/AGENTS.md` is the user's global agent rules file, not repo instructions for `ai/`. Refer to `ai/README.md` instead.
- Use helpers from `lib/setup-lib.sh` to preserve Windows/macOS/Linux support and `+`/`@` output.
- Do not symlink files that tools or machines also edit (`~/.gitconfig`, `~/.ssh/config`, agent settings).
  Merge or include into them via `lib/setup-lib.sh` helpers.
- Put multi-item declarations in shell scripts one item per line.
- Never commit private keys or secrets under `identity/`.
