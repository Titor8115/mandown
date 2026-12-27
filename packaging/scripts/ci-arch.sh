#!/bin/sh
# Run inside an Arch Linux container as root.  Builds the package as an
# unprivileged user (makepkg refuses to run as root) and copies the result
# into $src/artifacts.
set -eu

unset CDPATH

src=${1:-/src}
work=${2:-/tmp/mandown-build}

rm -rf "$work"
mkdir -p "$work"
cp -a "$src"/. "$work"/

if ! id builder >/dev/null 2>&1; then
    useradd -m builder
fi
chown -R builder:builder "$work"

su - builder -c "cd '$work' && ./packaging/scripts/build-arch.sh"

mkdir -p "$src/artifacts"
cp "$work"/dist/*.pkg.tar.* "$src/artifacts/"
