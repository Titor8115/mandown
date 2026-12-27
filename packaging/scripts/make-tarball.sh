#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
version=$("$root/packaging/scripts/version.sh")
outdir=${1:-"$root/dist"}

mkdir -p "$outdir"
outdir=$(cd -- "$outdir" && pwd)
tarball=$outdir/mandown-$version.tar.gz
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

mkdir -p "$tmp/mandown-$version"

# Build from the working tree rather than `git archive` so that a local
# release can be prepared before the packaging files are committed.  Debian
# packaging is deliberately excluded from the upstream tarball; Debian keeps
# it in the separate debian/ directory.  Copying and pruning is used instead
# of `tar --exclude` so the script also works with BusyBox tar on Alpine.
cp -a "$root"/. "$tmp/mandown-$version"/
rm -rf "$tmp/mandown-$version/.git" \
    "$tmp/mandown-$version/debian" \
    "$tmp/mandown-$version/dist" \
    "$tmp/mandown-$version/build" \
    "$tmp/mandown-$version/artifacts" \
    "$tmp/mandown-$version/release"
rm -f "$tmp/mandown-$version/mdn" \
    "$tmp/mandown-$version/libmandown.a" \
    "$tmp/mandown-$version/libmandown.so"

tar -C "$tmp" -czf "$tarball" "mandown-$version"
printf '%s\n' "$tarball"
