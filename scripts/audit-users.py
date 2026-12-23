#!/usr/bin/env python3
"""Auditoria somente leitura de usuários locais em Linux."""

from __future__ import annotations

import pwd
import sys


def main() -> int:
    users = pwd.getpwall()
    uid_zero = [u.pw_name for u in users if u.pw_uid == 0]
    login_shells = {
        "/bin/bash",
        "/bin/sh",
        "/bin/zsh",
        "/usr/bin/bash",
        "/usr/bin/sh",
        "/usr/bin/zsh",
    }
    interactive = [
        (u.pw_name, u.pw_uid, u.pw_shell)
        for u in users
        if u.pw_shell in login_shells
    ]

    print("== Auditoria de usuários locais ==")
    print(f"Total de contas: {len(users)}")
    print(f"Contas com UID 0: {', '.join(uid_zero) or 'nenhuma'}")
    print("\nContas com shell interativo:")
    for name, uid, shell in sorted(interactive, key=lambda item: item[1]):
        print(f"- {name} (uid={uid}, shell={shell})")

    if len(uid_zero) > 1:
        print("\nALERTA: mais de uma conta com UID 0.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
