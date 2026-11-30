#!/bin/bash

# Assuming not set until this setup
# Other scripts in repository can rely on the env var
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Detect only supported systems
macos=
linux=
windows=

identity=
desktop=

for arg in "$@"; do
    case "$arg" in
        --identity) identity=1 ;;
        --desktop) desktop=1 ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

section_seen=
. "$DOTFILES_DIR/lib/setup-lib.sh"

case "$OSTYPE" in
    darwin*) macos=1 ;;
    linux*) linux=1 ;;
    msys*|mingw*) windows=1 ;;
esac

section "configs"

if [ ! -f "$HOME/.posix-profile" ]; then
    touch "$HOME/.posix-profile"
    echo "+ .posix-profile"
else
    echo "@ .posix-profile"
fi

lnk "shell/.bashrc" "$HOME/.bashrc"
lnk "config/nvim" "$HOME/.config/nvim"
lnk "config/zed/settings.json" "$HOME/.config/zed/settings.json"
lnk "config/zed/keymap.json" "$HOME/.config/zed/keymap.json"
lnk "config/zed/tasks.json" "$HOME/.config/zed/tasks.json"
lnk_tree "$DOTFILES_DIR/config/zed/themes" "$HOME/.config/zed/themes"

if [ -z "$windows" ]; then
    lnk "config/ghostty" "$HOME/.config/ghostty"
    lnk "config/rex" "$HOME/.config/rex"
    lnk "config/tmux" "$HOME/.config/tmux"
    lnk "shell/.zshrc" "$HOME/.zshrc"
fi

lnk "config/starship.toml" "$HOME/.config/starship.toml"
lnk "config/st" "$HOME/.config/st"

section "scripts"

scripts=("$DOTFILES_DIR/bin"/*)
if [ -n "$macos" ]; then
    scripts+=("$DOTFILES_DIR/bin/macos"/*)
fi
if [ -n "$linux" ]; then
    scripts+=("$DOTFILES_DIR/bin/linux"/*)
fi
for script in "${scripts[@]}"; do
    if [ ! -f "$script" ] || [ ! -x "$script" ]; then
        continue
    fi

    script_name="$(basename "$script")"
    lnk "${script#"$DOTFILES_DIR/"}" "$HOME/.local/bin/$script_name"
done

section "git"

lnk "config/git" "$HOME/.config/git/custom"

git_config_add_once "$HOME/.gitconfig" \
    "include.path" "$HOME/.config/git/custom/common.gitconfig"

"$DOTFILES_DIR/lib/install-delta.sh"

# ...will not work without my private key though :)
if [ -n "$identity" ]; then
    section "identity"

    if [ -z "$windows" ]; then
        chmod 600 "$DOTFILES_DIR/identity/ssh/config"
    fi

    lnk "identity/ssh/config" "$HOME/.ssh/dotfiles.conf"
    lnk "identity/ssh/id_theremiblue.pub" "$HOME/.ssh/id_theremiblue.pub"
    ssh_config_include_once "$HOME/.ssh/config" "dotfiles.conf"

    lnk "identity/openpgp/public-key.asc" "$HOME/.config/openpgp/public-key.asc"

    lnk "identity/git.gitconfig" "$HOME/.config/git/identity.gitconfig"
    git_config_add_once "$HOME/.gitconfig" \
        "include.path" "$HOME/.config/git/identity.gitconfig"
fi

bash "$DOTFILES_DIR/ai/setup.sh"

if [ -n "$macos" ]; then
    section "macos"

    "$DOTFILES_DIR/bin/macos/install-fonts"
fi

if [ -n "$linux" ]; then
    if [ -n "$desktop" ]; then
        section "linux"

        bash "$DOTFILES_DIR/linux/desktop.sh"
    fi
fi

if [ -n "$windows" ]; then
    section "windows"

    bash "$DOTFILES_DIR/lib/fix-windows-terminal.sh"
fi
