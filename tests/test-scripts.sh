#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

bash -n "$ROOT/scripts/healthcheck.sh"
bash -n "$ROOT/scripts/backup-rotate.sh"
python3 -m py_compile "$ROOT/scripts/audit-users.py" "$ROOT/scripts/disk-alert.py"

mkdir -p "$TMP/source" "$TMP/backups"
echo "conteudo de teste" > "$TMP/source/arquivo.txt"

"$ROOT/scripts/backup-rotate.sh" --source "$TMP/source" --dest "$TMP/backups" --keep-days 7 --dry-run
test -z "$(find "$TMP/backups" -type f -print -quit)"

"$ROOT/scripts/backup-rotate.sh" --source "$TMP/source" --dest "$TMP/backups" --keep-days 7
test -n "$(find "$TMP/backups" -name 'backup-*.tar.gz' -print -quit)"

python3 "$ROOT/scripts/audit-users.py" >/dev/null
python3 "$ROOT/scripts/disk-alert.py" --threshold 101 / >/dev/null

echo "Todos os testes passaram."
