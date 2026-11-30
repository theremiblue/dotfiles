# Shell Guide

- `.profile` is the global PC-agnostic configuration and includes the machine-specific `~/.posix-profile`.
- Keep shell-specific configuration in its respective rc file.
- Machine-specific shell config belongs in `~/.posix-profile`, not shell-specific rc file.
- Add any new category of configuration as a separate `.sh` script and include it from `.profile`.
- Put OS-specific configuration in its respective OS script (e.g. `macos.sh`).
