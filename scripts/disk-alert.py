#!/usr/bin/env python3
"""Checa uso de disco e alerta acima de um limite percentual."""

from __future__ import annotations

import argparse
import shutil
import sys


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--threshold",
        type=float,
        default=85.0,
        help="Limite percentual de uso para alerta (padrão: 85)",
    )
    parser.add_argument(
        "paths",
        nargs="*",
        default=["/"],
        help="Caminhos/pontos de montagem para checar (padrão: /)",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    alert = False

    for path in args.paths:
        try:
            usage = shutil.disk_usage(path)
        except OSError as exc:
            print(f"{path}: erro ao ler disco ({exc})", file=sys.stderr)
            alert = True
            continue

        percent = (usage.used / usage.total) * 100 if usage.total else 0.0
        status = "ALERTA" if percent >= args.threshold else "OK"
        if status == "ALERTA":
            alert = True
        print(
            f"{path}: {percent:.1f}% usado "
            f"({usage.used // (1024**3)} GiB de {usage.total // (1024**3)} GiB) [{status}]"
        )

    return 1 if alert else 0


if __name__ == "__main__":
    raise SystemExit(main())
