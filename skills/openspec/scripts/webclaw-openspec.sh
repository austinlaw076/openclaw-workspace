#!/usr/bin/env bash
set -euo pipefail

repo=/home/austin/Projects/workspace/projects/webclaw
cd "$repo"

cmd=${1:-status}
shift || true

case "$cmd" in
  status)
    openspec status --json "$@"
    ;;
  list)
    openspec list --json "$@"
    ;;
  validate)
    openspec validate --all --json "$@"
    ;;
  show)
    openspec show "$@"
    ;;
  raw)
    openspec "$@"
    ;;
  pwd)
    pwd
    ;;
  files)
    find openspec -maxdepth 3 -type f | sort
    ;;
  *)
    echo "Usage: $0 {status|list|validate|show|raw|pwd|files} [args...]" >&2
    exit 2
    ;;
esac
