#!/bin/zsh -f
set -eu
preview=false
[[ "${1:-}" == --dry-run ]] && { preview=true; shift; }
template="${1-2007.09.DR.Boris}"
if (( $# > 1 )) || [[ -z "$template" || "$template" == -* || "$template" == */* ]]; then
    print -u2 "Usage: ${0:t} [--dry-run] [prefix]"
    exit 64
fi
counter=1
for file in ./*(N.); do
    suffix=''
    [[ -n "${file:e}" ]] && suffix=".${file:e}"
    printf -v dest './%s-%03d%s' "$template" "$counter" "$suffix"
    ((counter++))
    [[ "$file" == "$dest" ]] && continue
    if [[ -e "$dest" || -L "$dest" ]]; then
        print -u2 -r -- "Skipping existing destination: $dest"
        continue
    fi
    print -r -- "$file -> $dest"
    $preview || mv -n -- "$file" "$dest"
done
