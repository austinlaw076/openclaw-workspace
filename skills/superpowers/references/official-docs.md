# Superpowers official docs + local notes

## Official sources

- Main repo: <https://github.com/obra/superpowers>
- Marketplace repo: <https://github.com/obra/superpowers-marketplace>
- Raw README: <https://raw.githubusercontent.com/obra/superpowers/main/README.md>
- Codex guide: <https://github.com/obra/superpowers/blob/main/docs/README.codex.md>
- Raw Codex guide: <https://raw.githubusercontent.com/obra/superpowers/main/docs/README.codex.md>
- Blog post: <https://blog.fsck.com/2025/10/09/superpowers/>

## Official summary

Superpowers is a development workflow system built from composable skills. The README describes a common path:

1. `brainstorming`
2. `using-git-worktrees`
3. `writing-plans`
4. `subagent-driven-development` or `executing-plans`
5. `test-driven-development`
6. `requesting-code-review`
7. `finishing-a-development-branch`

The official docs stress that skills should trigger automatically based on task type, but it is also valid to call them out explicitly in prompts.

## Codex-specific notes from official docs

The official Codex docs say Codex discovers skills from `~/.agents/skills/` at startup. Superpowers is commonly exposed by making a symlink:

```text
~/.agents/skills/superpowers/ -> ~/.codex/superpowers/skills/
```

The docs specifically mention the `using-superpowers` skill as the entry point that teaches skill usage discipline.

## Local machine notes

### Codex-facing local path
- `/home/austin/.codex/skills/using-superpowers`

### Claude plugin cache
- `/home/austin/.claude/plugins/cache/superpowers-marketplace/superpowers/4.3.1`
- plugin metadata says:
  - name: `superpowers`
  - version: `4.3.1`
  - author: `Jesse Vincent`
  - homepage/repo: `https://github.com/obra/superpowers`

### Enabled Claude plugins on this machine
- `superpowers@superpowers-marketplace`
- `double-shot-latte@superpowers-marketplace`
- `episodic-memory@superpowers-marketplace`
- `claude-session-driver@superpowers-marketplace`

## Practical guidance for OpenClaw

OpenClaw itself does not expose these Claude marketplace plugins as first-class tools. Use this skill to:

- identify local install paths
- write accurate handoff prompts for Claude Code / Codex
- map user requests onto official Superpowers workflow names
- avoid inventing fake native integration
