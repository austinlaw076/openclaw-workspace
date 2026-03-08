#!/usr/bin/env bash
set -euo pipefail

echo '== codex skill path =='
for p in \
  /home/austin/.codex/skills/using-superpowers \
  /home/austin/.claude/plugins/cache/superpowers-marketplace/superpowers/4.3.1 \
  /home/austin/.claude/plugins/cache/superpowers-marketplace/episodic-memory/1.0.15 \
  /home/austin/.claude/plugins/cache/superpowers-marketplace/claude-session-driver/1.0.1 \
  /home/austin/.claude/plugins/cache/superpowers-marketplace/double-shot-latte/1.2.0
 do
  if [ -e "$p" ]; then
    echo "FOUND $p"
  else
    echo "MISSING $p"
  fi
done

echo
echo '== enabled Claude plugins =='
python3 - <<'PY'
import json, pathlib
p = pathlib.Path('/home/austin/.claude/settings.json')
if not p.exists():
    print('settings.json missing')
    raise SystemExit(0)
data = json.loads(p.read_text())
for k, v in (data.get('enabledPlugins') or {}).items():
    print(f'{k}={v}')
PY
