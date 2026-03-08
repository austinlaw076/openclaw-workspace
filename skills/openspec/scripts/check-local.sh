#!/usr/bin/env bash
set -euo pipefail

echo '== openspec binary =='
command -v openspec || true
openspec --version 2>/dev/null || true

echo
echo '== common local paths =='
for p in \
  /home/austin/.local/bin/openspec \
  /home/austin/.local/lib/node_modules/@fission-ai/openspec \
  /home/austin/.config/openspec \
  /home/austin/Projects/workspace/projects/webclaw/openspec
 do
  if [ -e "$p" ]; then
    echo "FOUND $p"
  else
    echo "MISSING $p"
  fi
done

echo
echo '== nearby openspec directories =='
find /home/austin/Projects/workspace/projects -maxdepth 3 -type d -name openspec 2>/dev/null | sort | sed -n '1,80p'
