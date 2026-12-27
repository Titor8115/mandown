#!/bin/sh
# Run inside an Alpine Linux container as root.  Builds the package as an
# unprivileged user (abuild refuses to run as root) and copies the result
# into $src/artifacts.
set -eu

unset CDPATH

src=${1:-/src}
work=${2:-/tmp/mandown-build}

rm -rf "$work"
mkdir -p "$work"
cp -a "$src"/. "$work"/

if ! id builder >/dev/null 2>&1; then
    adduser -D builder
fi
if grep -q '^abuild:' /etc/group 2>/dev/null; then
    addgroup builder abuild 2>/dev/null || true
fi
chown -R builder:builder "$work"

su - builder -c "cd '$work' && ./packaging/scripts/build-alpine.sh"

mkdir -p "$src/artifacts"
cp "$work"/dist/*.apk "$src/artifacts/"
