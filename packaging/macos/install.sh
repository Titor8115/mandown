#!/bin/sh
set -eu

unset CDPATH

here=$(cd -- "$(dirname -- "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
bindir=${BINDIR:-"$prefix/bin"}
libdir=${LIBDIR:-"$prefix/lib/mandown"}
docdir=${DOCDIR:-"$prefix/share/doc/mandown"}

install -d "$bindir" "$libdir" "$docdir"
install -m755 "$here/bin/mdn" "$bindir/mdn"
cp -R "$here/lib/mandown/." "$libdir/"
cp -R "$here/share/doc/mandown/." "$docdir/"

if command -v xattr >/dev/null 2>&1; then
    xattr -dr com.apple.quarantine "$bindir/mdn" "$libdir" "$docdir" \
        2>/dev/null || true
fi

printf 'Installed mdn to %s/mdn\n' "$bindir"
