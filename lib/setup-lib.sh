. "$DOTFILES_DIR/lib/path-lib.sh"

DOTFILES_LINK_DIR="$(native_path "$DOTFILES_DIR")"

backup() {
    local target="$1"

    if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        return
    fi

    mv "$target" "$target.backup.$(date +%Y%m%d_%H%M%S)"
}

section() {
    local name="$1"

    if [ -n "$section_seen" ]; then
        echo
    fi

    echo "==> $name"
    section_seen=1
}

lnk() {
    local path="$1"
    local source="$DOTFILES_LINK_DIR/$path"
    local target="$2"
    local name="$(basename "$path")"

    if native_link_matches "$source" "$target"; then
        echo "@ $name"
        return
    fi

    mkdir -p "$(dirname "$target")"

    backup "$target"
    native_link "$source" "$target"

    echo "+ $name"
}

dir() {
    local target="$1"
    local name="$(basename "$target")"

    if [ -d "$target" ] && [ ! -L "$target" ]; then
        echo "@ $name"
        return
    fi

    backup "$target"
    mkdir -p "$target" || exit

    echo "+ $name"
}

gen() {
    local path="$1"
    local generator="$DOTFILES_DIR/$path"
    local target="$2"
    local name="$(basename "$target")"
    local tmp

    tmp="$(mktemp /tmp/dotfiles.XXXXXX)"
    "$generator" > "$tmp" || exit

    if [ -f "$target" ] && cmp -s "$tmp" "$target"; then
        rm "$tmp"
        echo "@ $name"
        return
    fi

    mkdir -p "$(dirname "$target")" || exit

    backup "$target" || exit
    mv "$tmp" "$target" || exit

    echo "+ $name"
}

lnk_tree() {
    local source="$1"
    local target="$2"
    local file
    local path

    while IFS= read -r file; do
        if [ ! -f "$file" ]; then
            continue
        fi

        path="${file#"$source/"}"
        lnk "${file#"$DOTFILES_DIR/"}" "$target/$path"
    done < <(
        find "$source" -type f | sort
    )
}

git_config_add_once() {
    local file="$1"
    local key="$2"
    local value="$3"

    if git config --file "$file" --get-all "$key" | grep -qF "$value"; then
        return
    fi

    git config --file "$file" --add "$key" "$value"
}

json_set_string() {
    local file="$1"
    local key="$2"
    local value="$3"
    local name="$(basename "$file")"
    local tmp

    if ! command -v jq >/dev/null 2>&1; then
        echo "! $name (jq missing)" >&2
        return 1
    fi

    if [ -f "$file" ] && [ "$(jq -r --arg k "$key" '.[$k] // empty' "$file")" = "$value" ]; then
        echo "@ $name"
        return
    fi

    mkdir -p "$(dirname "$file")"
    tmp="$(mktemp /tmp/dotfiles.XXXXXX)"
    if [ -f "$file" ]; then
        jq --arg k "$key" --arg v "$value" '.[$k] = $v' "$file" > "$tmp"
    else
        jq -n --arg k "$key" --arg v "$value" '{($k): $v}' > "$tmp"
    fi
    mv "$tmp" "$file"
    echo "+ $name"
}

toml_set_string() {
    local file="$1"
    local key="$2"
    local value="$3"
    local name="$(basename "$file")"
    local line="$key = \"$value\""
    local tmp

    if [ -f "$file" ] && grep -qxF "$line" "$file"; then
        echo "@ $name"
        return
    fi

    mkdir -p "$(dirname "$file")"
    tmp="$(mktemp /tmp/dotfiles.XXXXXX)"
    if [ -f "$file" ] && grep -qE "^[[:space:]]*${key}[[:space:]]*=" "$file"; then
        awk -v k="$key" -v repl="$line" '
            $0 ~ "^[[:space:]]*" k "[[:space:]]*=" && !done { print repl; done = 1; next }
            { print }
        ' "$file" > "$tmp"
    elif [ -f "$file" ]; then
        cat "$file" > "$tmp"
        printf '%s\n' "$line" >> "$tmp"
    else
        printf '%s\n' "$line" > "$tmp"
    fi
    mv "$tmp" "$file"
    echo "+ $name"
}

ssh_config_has_include() {
    local file="$1"
    local include_path="$2"

    awk -v target="$include_path" '
        tolower($1) == "include" {
            for (i = 2; i <= NF; i++) {
                if ($i == target) {
                    found = 1
                }
            }
        }
        END { exit(found ? 0 : 1) }
    ' "$file"
}

ssh_config_include_once() {
    local file="$1"
    local include_path="$2"
    local dir_path
    local tmp

    dir_path="$(dirname "$file")"
    mkdir -p "$dir_path"

    if [ -z "$windows" ]; then
        chmod 700 "$dir_path"
    fi

    if [ ! -f "$file" ]; then
        touch "$file"
        if [ -z "$windows" ]; then
            chmod 600 "$file"
        fi
    fi

    if ssh_config_has_include "$file" "$include_path"; then
        echo "@ ssh-include"
        return
    fi

    tmp="$(mktemp /tmp/dotfiles.XXXXXX)"
    if [ -s "$file" ]; then
        printf 'Include %s\n\n' "$include_path" > "$tmp"
        cat "$file" >> "$tmp"
    else
        printf 'Include %s\n' "$include_path" > "$tmp"
    fi
    mv "$tmp" "$file"

    if [ -z "$windows" ]; then
        chmod 600 "$file"
    fi

    echo "+ ssh-include"
}

cleanup_find() {
    find "${cleanup_dirs[@]}" -maxdepth 1 "$@" 2>/dev/null
}

cleanup_collect_backups() {
    local file

    while IFS= read -r file; do
        cleanup_files+=("$file")
    done < <(
        cleanup_find -name "*.backup.*"
    )
}

cleanup_collect_stale_links() {
    local link
    local target

    while IFS= read -r link; do
        if [ -e "$link" ]; then
            continue
        fi

        target="$(readlink "$link")"

        if [ "${target#"$DOTFILES_DIR"}" = "$target" ] &&
            [ "${target#"$DOTFILES_LINK_DIR"}" = "$target" ]; then
            continue
        fi

        cleanup_files+=("$link")
    done < <(
        cleanup_find -type l
    )
}

cleanup_confirm() {
    local confirm
    local file

    for file in "${cleanup_files[@]}"; do
        echo "$file"
    done

    echo

    read -rp "Delete ${#cleanup_files[@]} files? [y/N]: " confirm < /dev/tty

    if [[ "$confirm" != [yY] ]]; then
        echo "@ skipped"
        exit 0
    fi
}

cleanup_delete() {
    local file

    for file in "${cleanup_files[@]}"; do
        rm -r "$file"
        echo "- $file"
    done
}
