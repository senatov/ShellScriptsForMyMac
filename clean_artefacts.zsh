#!/bin/zsh

# Папка для "мусора"
TRASH="$HOME/.trash"
mkdir -p "$TRASH"

echo "\n📦 Перемещение следов 'kasper' в $TRASH\n"

# Поиск и обработка всех путей, где есть 'kasper'
[[ -t 0 ]] || { print -u2 "Interactive terminal required"; exit 1; }
sudo find / -ipath "$TRASH" -prune -o -iname '*kpm*' -print0 2>/dev/null | while IFS= read -r -d '' candidate; do
    echo "\n🔎 Найдено: \"$candidate\""
    read "answer?Переместить в корзину? (y/n): " </dev/tty || exit 1

    if [[ "$answer" == "y" ]]; then
        dest="$TRASH${candidate}"
        dest_dir=$(dirname "$dest")

        echo "📁 Создаю структуру: \"$dest_dir\""
        sudo mkdir -p "$dest_dir" || exit 1

        echo "🚚 Перемещаю → \"$dest\""
        sudo mv -n "$candidate" "$dest" || exit 1
    else
        echo "⏭ Пропущено"
    fi
done

echo "\n✅ Готово. Всё перенесено в ~/.trash (с подтверждением)"
