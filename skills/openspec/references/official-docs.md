# OpenSpec official docs + local notes

## Official sources

- Website: <https://openspec.dev/>
- GitHub: <https://github.com/Fission-AI/OpenSpec>
- Getting started: <https://github.com/Fission-AI/OpenSpec/blob/main/docs/getting-started.md>
- CLI reference: <https://github.com/Fission-AI/OpenSpec/blob/main/docs/cli.md>
- Commands reference: <https://github.com/Fission-AI/OpenSpec/blob/main/docs/commands.md>
- Installation: <https://github.com/Fission-AI/OpenSpec/blob/main/docs/installation.md>

## Key ideas from official docs

### Purpose
OpenSpec is a spec-driven development framework for AI coding assistants. It creates and maintains an `openspec/` directory so change proposals, delta specs, design notes, and tasks stay structured.

### Default quick path

```text
/opsx:propose -> /opsx:apply -> /opsx:archive
```

### Expanded path

```text
/opsx:new -> /opsx:ff or /opsx:continue -> /opsx:apply -> /opsx:verify -> /opsx:archive
```

### Standard folder layout

```text
openspec/
├── specs/
│   └── <domain>/spec.md
├── changes/
│   └── <change-name>/
│       ├── proposal.md
│       ├── design.md
│       ├── tasks.md
│       └── specs/
│           └── <domain>/spec.md
└── config.yaml
```

### Artifact meanings

- `proposal.md`: why + what
- `design.md`: how
- `tasks.md`: implementation checklist
- `changes/<change>/specs/`: delta requirements (`ADDED`, `MODIFIED`, `REMOVED`)

### CLI split: human vs agent
The official CLI docs distinguish interactive human commands from JSON-friendly commands for agents.

Prefer these for automation:

- `openspec list --json`
- `openspec show <item> --json`
- `openspec validate --all --json`
- `openspec status --json`
- `openspec instructions --json`
- `openspec templates --json`
- `openspec schemas --json`

Human-first / interactive commands include:

- `openspec init`
- `openspec view`
- `openspec config edit`
- `openspec feedback`
- `openspec completion install`

## Local machine notes

- Binary: `/home/austin/.local/bin/openspec`
- Package: `/home/austin/.local/lib/node_modules/@fission-ai/openspec`
- Config dir: `/home/austin/.config/openspec`
- Known project OpenSpec folder: `/home/austin/Projects/workspace/projects/webclaw/openspec`
