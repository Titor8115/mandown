#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
version=$("$root/packaging/scripts/version.sh")
outdir=${1:-"$root/dist"}

"$root/packaging/scripts/make-tarball.sh" "$outdir" >/dev/null
orig=$outdir/mandown_$version.orig.tar.gz
mv "$outdir/mandown-$version.tar.gz" "$orig"
printf '%s\n' "$orig"
