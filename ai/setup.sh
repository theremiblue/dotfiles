#!/bin/bash
set -e

AI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$AI_DIR/.." && pwd)"

if [ -z "$DOTFILES_LINK_DIR" ]; then
    . "$DOTFILES_DIR/lib/setup-lib.sh"
fi

link_skills() {
    local target_dir="$1"
    local skill
    local name

    for skill in "$DOTFILES_DIR/ai/skills"/*; do
        if [ ! -d "$skill" ]; then
            continue
        fi

        name="$(basename "$skill")"
        lnk "ai/skills/$name" "$target_dir/$name"
    done
}

section "ai"

lnk "ai/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"
link_skills "$HOME/.gemini/config/skills"
json_set_string "$HOME/.gemini/antigravity-cli/settings.json" "verbosity" "low"

lnk "ai/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"
lnk "ai/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link_skills "$HOME/.claude/skills"

lnk "ai/AGENTS.md" "$HOME/.codex/AGENTS.md"
toml_set_string "$HOME/.codex/config.toml" "model_verbosity" "low"

lnk "ai/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"

link_skills "$HOME/.agents/skills"
