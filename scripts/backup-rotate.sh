#!/usr/bin/env bash
# Backup compactado com rotação por idade.
set -euo pipefail

SOURCE=""
DEST=""
KEEP_DAYS=7
DRY_RUN=0

usage() {
  cat <<'EOF'
Uso: backup-rotate.sh --source DIR --dest DIR [--keep-days N] [--dry-run]

Cria backup-AAAAMMDD-HHMMSS.tar.gz a partir de --source em --dest e
remove backups antigos (backup-*.tar.gz) com mais de --keep-days dias.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source) SOURCE="${2:-}"; shift 2 ;;
    --dest) DEST="${2:-}"; shift 2 ;;
    --keep-days) KEEP_DAYS="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opção desconhecida: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -z "$SOURCE" || -z "$DEST" ]]; then
  echo "Erro: --source e --dest são obrigatórios." >&2
  usage >&2
  exit 2
fi

if [[ ! -d "$SOURCE" ]]; then
  echo "Erro: diretório de origem não existe: $SOURCE" >&2
  exit 1
fi

if ! [[ "$KEEP_DAYS" =~ ^[0-9]+$ ]]; then
  echo "Erro: --keep-days deve ser um número inteiro." >&2
  exit 2
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE="$DEST/backup-$STAMP.tar.gz"
SOURCE_PARENT="$(dirname "$SOURCE")"
SOURCE_NAME="$(basename "$SOURCE")"

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] criaria: $ARCHIVE"
  echo "[dry-run] removeria em $DEST: backup-*.tar.gz com mais de $KEEP_DAYS dias"
  if [[ -d "$DEST" ]]; then
    find "$DEST" -maxdepth 1 -type f -name 'backup-*.tar.gz' -mtime +"$KEEP_DAYS" -print
  fi
  exit 0
fi

mkdir -p "$DEST"
tar -czf "$ARCHIVE" -C "$SOURCE_PARENT" "$SOURCE_NAME"
echo "Backup criado: $ARCHIVE"

find "$DEST" -maxdepth 1 -type f -name 'backup-*.tar.gz' -mtime +"$KEEP_DAYS" -print -delete
