---
name: superpowers
description: Superpowers workflow guidance for Claude Code and Codex using the official obra/superpowers skill system. Use when the user mentions Superpowers, `using-superpowers`, brainstorming, writing plans, subagent-driven-development, systematic debugging, test-driven-development, or wants Codex/Claude Code to follow the Superpowers workflow. Covers local install discovery, official docs, and how the local machine exposes Superpowers for Codex and Claude.
---

# Superpowers

Use this skill when work should follow the official `obra/superpowers` workflow instead of ad-hoc coding.

## Local install

### Codex-facing skill path
- `/home/austin/.codex/skills/using-superpowers`

### Claude plugin cache
- `/home/austin/.claude/plugins/cache/superpowers-marketplace/superpowers/4.3.1`
- `/home/austin/.claude/plugins/cache/superpowers-marketplace/episodic-memory/1.0.15`
- `/home/austin/.claude/plugins/cache/superpowers-marketplace/claude-session-driver/1.0.1`
- `/home/austin/.claude/plugins/cache/superpowers-marketplace/double-shot-latte/1.2.0`

Run `scripts/check-local.sh` when you need to verify the local installation and enabled Claude plugins.

## Use pattern

1. Read `references/official-docs.md` for the official workflow and platform-specific installation model.
2. Determine whether the request is really a Superpowers workflow request, for example:
   - brainstorming / spec refinement
   - writing a detailed implementation plan
   - strict TDD
   - systematic debugging
   - subagent-driven execution
   - finishing a development branch
3. If the user wants Claude Code or Codex to do the work, hand off to the appropriate coding runtime and explicitly mention the intended Superpowers workflow in the task prompt.
4. Do not pretend OpenClaw natively runs Claude plugin marketplace commands. This skill is for path-finding, workflow mapping, and better handoff prompts.

## Important mapping

Common official Superpowers skills mentioned in docs:

- `brainstorming`
- `writing-plans`
- `subagent-driven-development`
- `executing-plans`
- `test-driven-development`
- `systematic-debugging`
- `requesting-code-review`
- `receiving-code-review`
- `using-git-worktrees`
- `finishing-a-development-branch`
- `using-superpowers`

## References

- Read `references/official-docs.md` for the official repo, Codex docs, and local install notes.
