---
name: openspec
description: OpenSpec spec-driven development workflow and CLI for repos that use an `openspec/` folder, especially the local WebClaw project at `/home/austin/Projects/workspace/projects/webclaw`. Use when the user mentions OpenSpec, `/opsx:*` commands, spec-driven development, proposal/design/tasks/spec deltas, or wants to plan/validate/archive work in WebClaw through OpenSpec. Covers inspecting local OpenSpec installs, operating the WebClaw repo's `openspec/` folder, reading or updating change artifacts, and using the `openspec` CLI safely.
---

# OpenSpec

Use OpenSpec for spec-first work in repositories that already have an `openspec/` directory, or when the user explicitly wants OpenSpec workflow.

## Local install

- Binary: `/home/austin/.local/bin/openspec`
- npm package: `/home/austin/.local/lib/node_modules/@fission-ai/openspec`
- user config: `/home/austin/.config/openspec`
- known local project: `/home/austin/Projects/workspace/projects/webclaw/openspec`

Run `scripts/check-local.sh` when you need to confirm the local install, version, config, or nearby OpenSpec folders.

## WebClaw-first workflow

When the user is talking about WebClaw, treat this repo as the default target:

- repo root: `/home/austin/Projects/workspace/projects/webclaw`
- OpenSpec dir: `/home/austin/Projects/workspace/projects/webclaw/openspec`

Read `references/webclaw-project.md` before changing WebClaw OpenSpec artifacts. Use `scripts/webclaw-openspec.sh` to run commands in the correct repo root without guessing paths.

## Default workflow

1. Detect whether the target repo already has `openspec/`.
2. For WebClaw, prefer `scripts/webclaw-openspec.sh status|list|validate` first.
3. For quick inspection, prefer agent-friendly CLI commands:
   - `openspec list --json`
   - `openspec status --json`
   - `openspec show <item> --json`
   - `openspec validate --all --json`
4. Before editing any change artifacts, read `references/official-docs.md` for folder layout and command semantics.
5. If the repo does not have OpenSpec yet and the user wants it added, use `openspec init` in the project root.
6. If a change already exists, update the relevant files under `openspec/changes/<change-name>/` instead of inventing a parallel format.
7. Validate after changes.

## Rules of thumb

- Treat `openspec/specs/` as the current source of truth.
- Treat `openspec/changes/<change>/specs/` as deltas, not a full duplicate spec set.
- Prefer `status`, `list`, `show`, and `validate` for automation; `init` and `view` are more human-oriented.
- Keep proposal, design, tasks, and spec deltas aligned; if one changes materially, check the others.
- When the user mentions `/opsx:propose`, `/opsx:apply`, `/opsx:archive`, or expanded commands like `/opsx:new`, map them back to the same artifact flow documented in the official references.
- In the current WebClaw repo state, `openspec/config.yaml` exists but there may be no active change yet; handle `No changes found` as a normal starting state, not a failure.

## References

- Read `references/official-docs.md` for official workflow, folder layout, and CLI behavior.
- Read `references/webclaw-project.md` for the local WebClaw repo mapping and current OpenSpec state.
