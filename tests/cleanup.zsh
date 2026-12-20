#!/bin/zsh -f
set -eu
script=${0:A:h:h}/cleanUp.zsh
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/home"
xcode="$HOME/Library/Developer/Xcode"
data="$xcode/DerivedData"
archive="$xcode/Archives/day/release.xcarchive"
report="$HOME/Library/Logs/DiagnosticReports/test.log"
mkdir -p "$data"/{stale,active} "$archive" "${report:h}" "$HOME/._folder" "$HOME/Documents"
touch "$data/active/new" "$HOME/.draft.swp" "$HOME/.DS_Store"
touch -t 202001010000 "$data"/{active,stale} "$archive" "$report" "$HOME/Documents/keep"
ln -s "$HOME/Documents" "$xcode/DocumentationCache"
preview=$("$script" -n --size --all-safe)
[[ "$preview" == *'Selected paths:'* && "$preview" != *'Xcode archives'* && "$preview" != *'── Trash'* ]]
[[ -e "$report" && -d "$data/stale" && -e "$HOME/.DS_Store" ]]
"$script" --yes --developer --logs
[[ ! -e "$report" && ! -e "$data/stale" && ! -e "$HOME/.DS_Store" ]]
[[ -e "$data/active/new" && -d "$archive" && -e "$HOME/.draft.swp" && -d "$HOME/._folder" ]]
mv "$xcode" "$HOME/Documents/Xcode"
mv "$HOME/Library/Developer" "$HOME/developer-original"
ln -s "$HOME/Documents" "$HOME/Library/Developer"
"$script" --yes --archives
[[ -d "$HOME/Documents/Xcode/Archives/day/release.xcarchive" && -f "$HOME/Documents/keep" ]]
rm "$HOME/Library/Developer"
mv "$HOME/developer-original" "$HOME/Library/Developer"
mv "$HOME/Documents/Xcode" "$xcode"
"$script" --yes --archives
[[ ! -d "$archive" ]]
if "$script" -n --archive-days 0; then exit 1; fi
print 'Cleanup tests passed'
