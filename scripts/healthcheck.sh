#!/usr/bin/env bash
# Healthcheck somente leitura para servidores Linux.
set -u

section() {
  printf '\n== %s ==\n' "$1"
}

section "Sistema"
hostname 2>/dev/null || true
uname -srm 2>/dev/null || true
uptime 2>/dev/null || true

section "Memória"
if command -v free >/dev/null 2>&1; then
  free -h
else
  grep -E 'MemTotal|MemAvailable|SwapTotal|SwapFree' /proc/meminfo 2>/dev/null || true
fi

section "Disco"
df -h -x tmpfs -x devtmpfs 2>/dev/null || df -h

section "Serviços com falha (systemd)"
if command -v systemctl >/dev/null 2>&1; then
  systemctl --failed --no-pager 2>/dev/null || echo "systemctl indisponível ou sem permissão"
else
  echo "systemd não encontrado"
fi

section "Portas em escuta"
if command -v ss >/dev/null 2>&1; then
  ss -tuln 2>/dev/null | head -n 30
elif command -v netstat >/dev/null 2>&1; then
  netstat -tuln 2>/dev/null | head -n 30
else
  echo "ss/netstat não encontrados"
fi

section "Últimos logins"
if command -v last >/dev/null 2>&1; then
  last -n 5 2>/dev/null || true
else
  echo "comando last não encontrado"
fi
