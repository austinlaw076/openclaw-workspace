# WebClaw project workflow for OpenSpec

## Repo mapping

- repo root: `/home/austin/Projects/workspace/projects/webclaw`
- branch seen during integration: `feature/todo-block`
- package manager: `pnpm`
- workspace clue: `pnpm-workspace.yaml`
- OpenSpec folder: `/home/austin/Projects/workspace/projects/webclaw/openspec`

## Current known OpenSpec state

At the time this skill was connected:

- `openspec/config.yaml` exists
- `openspec status --json` in the repo returned `No changes found. Create one with: openspec new change <name>`
- No other OpenSpec artifact files were present under `openspec/`

Treat this as an initialized/minimal state, not a broken state.

## Practical workflow for WebClaw

### 1. Verify state

Run:

```bash
scripts/webclaw-openspec.sh status
scripts/webclaw-openspec.sh list
scripts/webclaw-openspec.sh validate
```

### 2. If no change exists yet

Create one from the WebClaw repo root using OpenSpec's normal workflow. Do not invent a custom folder layout outside `openspec/`.

### 3. When editing artifacts

Keep all WebClaw planning artifacts inside:

```text
openspec/changes/<change-name>/
```

Expected files:

- `proposal.md`
- `design.md`
- `tasks.md`
- `specs/<domain>/spec.md`

### 4. After edits

Run validation again from the repo root.

## Command style

For automation, prefer JSON output when available:

```bash
cd /home/austin/Projects/workspace/projects/webclaw
openspec status --json
openspec list --json
openspec validate --all --json
```

## When this reference is useful

Read this file when the request is about:

- WebClaw feature planning with OpenSpec
- `/opsx:*` workflow inside WebClaw
- finding the right repo/root for OpenSpec operations
- understanding why `No changes found` is currently expected
