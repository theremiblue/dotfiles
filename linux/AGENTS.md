# Linux Desktop Guide

- Reload Quickshell during development with `./linux/dev`.
- Use `install_system_file` in `linux/desktop.sh` for `/etc/*` targets.
- Put each MIME type on its own line in `xdg-mime default` calls.
- Niri config is modular KDL (`niri/config.kdl` includes `outputs.kdl`, `input.kdl`, `layout.kdl`, `rules.kdl`, `binds.kdl`).
- Reduce `local.kdl` when you can (do not rely on it).
- Register Quickshell singletons in `linux/quickshell/services/qmldir` and keep `//@ pragma` lines at the top of `linux/quickshell/shell.qml`.
