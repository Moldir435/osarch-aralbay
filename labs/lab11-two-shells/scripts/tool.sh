#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "Ошибка в строке $LINENO" >&2' ERR

while true; do
    echo
    echo "1 - место на диске"
    echo "2 - 10 самых больших файлов"
    echo "3 - последние 20 записей лога"
    echo "4 - кто сейчас в системе"
    echo "0 - выход"
    read -r -p "Выберите пункт: " choice || exit 0

    case "$choice" in
        1) df -h ;;
        2)
            read -r -p "Введите путь к папке: " path || exit 0
            if [[ -d "$path" ]]; then
                { find "$path" -type f -printf '%s %p\n' 2>/dev/null || true; } | sort -rn | sed -n '1,10p'
            else
                echo "Ошибка: такой папки нет. Пример: /var/log"
            fi
            ;;
        3) journalctl -n 20 --no-pager ;;
        4) loginctl list-sessions --no-pager ;;
        0) exit 0 ;;
        *) echo "Ошибка: введите 1, 2, 3, 4 или 0" ;;
    esac
done
