#!/bin/bash
set -eu
target="$HOME/CaptionDeck"
if [ -e "$target" ]; then echo "Move ~/CaptionDeck before reinstalling." >&2; exit 1; fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
curl -fsSL https://github.com/davghz/captiondeck/releases/download/v1.0.0/captiondeck-1.tar.gz -o deck.tar.gz
echo '1eeab9150f43361fce223b93cf0c21df3caa755c4861f50143cdde6ea14d04d6  deck.tar.gz' | shasum -a 256 -c -
tar -xzf deck.tar.gz
swiftc deck.swift -o captiondeck
mkdir "$target"
cp -R captiondeck deck.swift LICENSE.md example "$target/"
echo 'Try: ~/CaptionDeck/captiondeck ~/CaptionDeck/example/slides.tsv exports'
