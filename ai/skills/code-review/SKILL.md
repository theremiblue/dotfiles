---
name: code-review
description: >-
    Review code changes by spawning separate read-only subagents per review
    area (security, memory/low-level safety, correctness/regressions,
    maintainability/style) in parallel. Use when the user asks for a code
    review, PR review, or diff review.
---

# Code Review

## Steps

1. **Determine scope**:
    - Use the commit range, branch, PR, or files given by the user.
    - Otherwise use uncommitted changes (`git diff` + `git diff --staged`),
      or the current branch against its merge base.
    - If scope is ambiguous (e.g., both uncommitted changes and unmerged
      commits exist, or base branch is unclear), ask the user first.
    - Write the diff and changed file list once to a temporary or scratch
      file and pass that path to every subagent.

2. **Spawn one isolated read-only subagent per area in parallel**:
    - Never merge multiple review areas into one subagent or single pass.
    - **Security**: auth/authz, injection, secrets, path traversal, unsafe
      shell/command execution, insecure defaults, privilege boundaries.
      Follow the allowlist principle, not denylists. When reviewing custom
      agents, assess what the agent is allowed to do: keep the surface
      minimal and flag any tool or permission the agent does not need.
    - **Memory & Low-Level Safety** (separate subagent when touching C, C++,
      Rust, Zig, assembly, FFI, `unsafe`, allocators, or concurrency):
      UB, overflows, use-after-free, leaks, uninitialized memory,
      aliasing/lifetimes, data races, lock ordering, ABI/alignment.
    - **Correctness & Regressions**: logic bugs, edge cases, state/race
      issues, error handling, broken invariants, regressions.
    - **Maintainability & Style**: nesting depth, dead code, unnecessary
      abstractions, readability, repo `AGENTS.md` and formatting rules.
    - Spawn a separate subagent for performance, schemas, or public APIs
      when relevant.
    - Pass each subagent the diff file path, changed files, and its single
      area. Require only actionable findings (`severity`, `path:line`,
      problem, smallest fix) or `No actionable findings.`
    - If the harness cannot spawn subagents, tell the user instead of
      silently running one combined pass.

3. **Aggregate and verify**:
    - Wait for all subagents, then remove any `/tmp` diff file you created.
    - Deduplicate findings, verify `path:line` against actual files, and
      drop speculative or non-actionable nitpicks.

4. **Report**:
    - State the exact reviewed scope at the top (range/branch/working tree
      and changed files).
    - List only actionable findings:
      `[area] severity | path:line - problem - smallest fix`
    - Omit empty areas. If none exist, say so in one sentence.
    - Do not edit files unless the user asks to apply fixes.
