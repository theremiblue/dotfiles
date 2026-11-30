---
name: edit-rules
description: >-
    Create or edit an AGENTS.md file in response to a specific agent bad
    behaviour called out by the user. Use when the user corrects agent
    behaviour and wants a targeted, scoped rule persisted to a subdirectory,
    repo root, or global AGENTS.md.
---

# Edit Rules

## Steps

1. **Isolate the failure**: Identify the single concrete bad behaviour the user called out. Do not add speculative or preventive rules.
2. **Choose the narrowest scope**:
    - Subdirectory `<dir>/AGENTS.md` when the behaviour applies only to that folder.
    - Repo root `AGENTS.md` when it applies across the repository.
    - Global `~/dotfiles/ai/AGENTS.md` when it applies across all repositories.
    - Ask the user for scope only if genuinely ambiguous; if clear from context, proceed directly.
3. **Check existing rules**: Read the target `AGENTS.md` (if present) and parent `AGENTS.md` files to avoid duplicates or conflicts. Adding a new rule does not require user approval; always ask for explicit user approval before editing, replacing, or deleting any existing rule.
4. **Make a targeted edit**:
    - Write one concise, concrete rule (1–2 lines) addressing the exact failure.
    - Match the target file's format (plaintext for global `~/dotfiles/ai/AGENTS.md`; concise Markdown bullets for repo/subdirectory `AGENTS.md`).
    - Phrase rules so they remain valid if specific files or tools change.
    - Create the target `AGENTS.md` only if it does not exist yet.
5. **Report**: State the modified `AGENTS.md` path and the exact rule added or changed.
