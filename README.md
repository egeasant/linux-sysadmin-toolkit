# Linux SysAdmin Toolkit

Coleção de scripts em Bash e Python para automação de tarefas comuns de suporte e infraestrutura em servidores Linux.

> Projeto de estudo e portfólio. Os scripts foram escritos para uso em laboratório e ambientes controlados; revise antes de executar em produção.

## Scripts

| Script | Descrição |
|---|---|
| `scripts/healthcheck.sh` | Resumo rápido do sistema: uptime, carga, memória, disco, serviços com falha e portas em escuta. Somente leitura. |
| `scripts/backup-rotate.sh` | Backup compactado de um diretório com rotação por idade. Suporta `--dry-run`. |
| `scripts/audit-users.py` | Auditoria de usuários locais: contas com UID 0 e contas com shell interativo. Somente leitura. |
| `scripts/disk-alert.py` | Checa uso de disco por ponto de montagem e retorna código de saída diferente de zero acima do limite. |

## Uso

```bash
chmod +x scripts/*.sh

# Healthcheck somente leitura
./scripts/healthcheck.sh

# Simular backup sem gravar nada
./scripts/backup-rotate.sh --source /etc --dest /tmp/backups --keep-days 7 --dry-run

# Backup real
./scripts/backup-rotate.sh --source /etc --dest /tmp/backups --keep-days 7

# Auditoria de usuários
python3 scripts/audit-users.py

# Alerta de disco acima de 85%
python3 scripts/disk-alert.py --threshold 85
```

## Segurança

- Nenhum script pede ou armazena credenciais.
- `healthcheck.sh`, `audit-users.py` e `disk-alert.py` são somente leitura.
- `backup-rotate.sh` só apaga arquivos `backup-*.tar.gz` antigos dentro do diretório de destino informado e respeita `--dry-run`.

## Testes

```bash
bash tests/test-scripts.sh
```

## Licença

MIT. Veja `LICENSE`.
