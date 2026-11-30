# Library Guide

- Files in `lib/` are shared helpers, parsers, and templates sourced or invoked by scripts - they are not auto-linked to `~/.local/bin/` (and they shouldn't be).
- Keep `setup-lib.sh` and `path-lib.sh` compatible with macOS, Linux, and Windows Git Bash.
- `dev-parsers/` and `dev-templates/` support `bin/dev`, `bin/dev-init`, and `bin/dev-parse`.
