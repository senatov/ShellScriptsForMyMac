#!/bin/zsh -f
set -eo pipefail
preview=false
[[ "${1:-}" == --dry-run ]] && { preview=true; shift; }
(( $# == 0 )) || { print -u2 "Usage: ${0:t} [--dry-run]"; exit 64; }
find . -type f -name '*- Kopie.*' -print0 | while IFS= read -r -d '' file; do
  name=${file:t}
  dest="${file:h}/${name/- Kopie./.}"
  if [[ -e "$dest" || -L "$dest" ]]; then
    print -u2 -r -- "Skipping existing destination: $dest"
    continue
  fi
  print -r -- "$file -> $dest"
  $preview || mv -n -- "$file" "$dest"
done
