#!/bin/sh
# 配下の install.sh を全部実行する。引数はそのまま各 install.sh に渡す。
set -eu
SRC="$(cd "$(dirname "$0")" && pwd)"
for d in "$SRC"/*/; do
  [ -f "$d/install.sh" ] || continue
  echo "=== $(basename "$d") ==="
  sh "$d/install.sh" "$@"
done
