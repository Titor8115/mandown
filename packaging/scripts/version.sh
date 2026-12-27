#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
version=$(sed -n 's/^#define MANDOWN_VERSION "\([^"]*\)"$/\1/p' \
    "$root/parser/markdown.h")

if [ -z "$version" ]; then
    echo "version.sh: unable to read MANDOWN_VERSION from parser/markdown.h" >&2
    exit 1
fi

printf '%s\n' "$version"
