#!/usr/bin/env bash

set -euo pipefail

SCRIPT="$(realpath -- "$0")"
SCRIPT_DIR="$(dirname "$SCRIPT")"

if [ $# -ne 1 ]; then
    echo "Usage: $0 YYYY.MM.DD" >&2
    exit 1
fi

config="${SCRIPT_DIR}/config.json"
if ! revision="$(jq -er '.revision | select(type == "number" and . >= 0 and . == floor) | floor' "$config")"; then
    echo "error: could not read a non-negative integer 'revision' from ${config}" >&2
    exit 1
fi

date="$1"
repodate="${date//./\/}"

template="${SCRIPT_DIR}/arch-manifest-template.toml"
output_dir="${SCRIPT_DIR}/../rev${revision}/x86_64/arch"
output="${output_dir}/${date}.toml"

archive="archlinux-bootstrap-${date}-x86_64.tar.zst"
url="https://archive.archlinux.org/iso/${date}/${archive}"

wget "$url" -O "/tmp/${archive}"

hash="$(sha256sum "/tmp/${archive}" | awk '{print $1}')"

mkdir -p "$output_dir"
sed -e "s/%%revision%%/${revision}/g" -e "s|%%repodate%%|${repodate}|g" -e "s/%%date%%/${date}/g" -e "s/%%hash%%/${hash}/g" "$template" > "$output"

echo "done"
