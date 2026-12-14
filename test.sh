#!/bin/bash
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swiftc deck.swift -o "$tmp/deck"
"$tmp/deck" example/slides.tsv "$tmp/out"
for n in 01 02; do
  meta=$(sips -g pixelWidth -g pixelHeight -g hasAlpha "$tmp/out/$n.png")
  grep -q 'pixelWidth: 1320' <<< "$meta"
  grep -q 'pixelHeight: 2868' <<< "$meta"
  grep -q 'hasAlpha: no' <<< "$meta"
done
reject() {
  if "$tmp/deck" "$1" "$2" > "$tmp/log" 2>&1; then exit 1; fi
  grep -F "$3" "$tmp/log"
}
reject example/slides.tsv "$tmp/out" 'Choose a new output folder'
cp example/day.png "$tmp"
cp example/slides.tsv "$tmp/input"
printf 'missing.png\t123456\tMissing\n' >> "$tmp/input"
reject "$tmp/input" "$tmp/bad" 'Slide 3: need a readable portrait screenshot'
test ! -e "$tmp/bad"
printf 'day.png\tZZZZZZ\tOops\n' > "$tmp/input"
reject "$tmp/input" "$tmp/bad" 'six-digit hex color'
echo 'PASS: two PNGs, existing folder, missing image, malformed color'
