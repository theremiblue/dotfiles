# AI Configuration

Agent-agnostic global rules (`AGENTS.md`) and setup for all supported agents (`antigravity`, `pi`, `claude`, `codex`, `opencode`).

```bash
./ai/setup.sh
```

## Policies

- Edit `AGENTS.md` only when encountering specific agent bad behaviour.
  Prompts are spells. Not deterministic rules. Don't try to guess a spell.
- Use the `edit-rules` skill (`ai/skills/edit-rules/SKILL.md`) to add or update targeted rules in subdirectory, repo root, or global (`ai/AGENTS.md`) configuration.
