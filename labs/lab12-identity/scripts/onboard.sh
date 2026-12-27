#!/usr/bin/env bash
set -euo pipefail

name="${1:-}"
if [[ ! "$name" =~ ^[a-z][a-z0-9_-]{2,19}$ ]]; then
    echo "Использование: sudo bash onboard.sh <имя> (латиницей, 3-20 символов)" >&2
    exit 1
fi
if [[ $EUID -ne 0 ]]; then
    echo "Ошибка: запустите через sudo" >&2
    exit 1
fi
if id "$name" &>/dev/null; then
    echo "Отказ: пользователь $name уже существует. Ничего не изменено." >&2
    exit 2
fi

read -r -s -p "Временный пароль для $name: " password
echo
if [[ ${#password} -lt 8 ]]; then
    echo "Ошибка: пароль должен быть не короче 8 символов" >&2
    exit 1
fi

getent group employees >/dev/null || groupadd employees
useradd -m -s /bin/bash -G employees "$name"
echo "$name:$password" | chpasswd
chage -d 0 "$name"
chmod 700 "/home/$name"
echo "Готово: создан пользователь $name"