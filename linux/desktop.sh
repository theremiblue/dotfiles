#!/bin/bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$DOTFILES_DIR/lib/setup-lib.sh"

"$DOTFILES_DIR/linux/packages.sh" "$@"

install_system_file() {
    local src="$1"
    local dst="$2"
    local label="$3"

    if [ ! -f "$dst" ] || ! cmp -s "$src" "$dst"; then
        sudo install -Dm644 "$src" "$dst"
        echo "+ $label"
    else
        echo "@ $label"
    fi
}

set_mime_associations() {
    echo "Setting MIME associations..."

    xdg-settings set default-web-browser librewolf.desktop

    xdg-mime default librewolf.desktop \
        x-scheme-handler/http \
        x-scheme-handler/https \
        text/html \
        application/xhtml+xml

    xdg-mime default thunar.desktop \
        inode/directory

    xdg-mime default org.gnome.Loupe.desktop \
        image/png \
        image/jpeg \
        image/webp \
        image/gif \
        image/bmp \
        image/tiff

    xdg-mime default vlc.desktop \
        video/mp4 \
        video/x-matroska \
        video/webm \
        video/x-msvideo \
        video/quicktime \
        video/mpeg \
        video/x-ms-wmv

    xdg-mime default org.strawberrymusicplayer.strawberry.desktop \
        audio/flac \
        audio/x-flac \
        audio/mpeg \
        audio/ogg \
        audio/wav \
        audio/x-wav \
        audio/mp4 \
        audio/aac

    echo "MIME associations set."
}

install_keyd_config() {
    if ! command -v keyd >/dev/null 2>&1; then
        echo "keyd is not installed; skipping keyd service setup" >&2
        return 1
    fi

    install_system_file \
        "$DOTFILES_DIR/linux/keyd/default.conf" \
        "/etc/keyd/default.conf" \
        "keyd/default.conf"

    if systemctl is-active --quiet keyd; then
        sudo keyd reload
        return
    fi

    sudo systemctl enable --now keyd
}

enable_pcscd() {
    if ! systemctl list-unit-files pcscd.socket >/dev/null 2>&1; then
        return
    fi

    if systemctl is-enabled --quiet pcscd.socket && systemctl is-active --quiet pcscd.socket; then
        return
    fi

    sudo systemctl enable --now pcscd.socket
}

install_nvidia_profile() {
    if ! command -v nvidia-smi >/dev/null 2>&1 && [ ! -d /etc/nvidia ]; then
        return
    fi

    install_system_file \
        "$DOTFILES_DIR/linux/nvidia/50-limit-free-buffer-pool-in-wayland-compositors.json" \
        "/etc/nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json" \
        "nvidia-application-profiles/50-limit-free-buffer-pool-in-wayland-compositors.json"
}

set_dark_theme() {
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    fi
}

lnk "linux/niri" "$HOME/.config/niri"
lnk "linux/quickshell" "$HOME/.config/quickshell"
lnk "linux/fontconfig/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"
lnk "linux/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
lnk "linux/gtk-4.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
lnk "linux/xfce4/helpers.rc" "$HOME/.config/xfce4/helpers.rc"
lnk "linux/Thunar/uca.xml" "$HOME/.config/Thunar/uca.xml"
lnk "linux/librewolf/librewolf.overrides.cfg" "$HOME/.config/librewolf/librewolf/librewolf.overrides.cfg"
"$DOTFILES_DIR/bin/linux/install-fonts"

lnk "linux/wallpaper.jpg" "$HOME/.config/wallpapers/main.jpg"

install_nvidia_profile
install_keyd_config
enable_pcscd
set_dark_theme
set_mime_associations
