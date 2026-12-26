#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p .tmp/arms art
g++ -O3 -std=c++17 rig.cpp -o .tmp/arms/generate
(cd .tmp/arms && ./generate)
for f in .tmp/arms/*.tga; do
    convert "$f" -resize 66.667% "art/$(basename "$f" .tga).png"
done
