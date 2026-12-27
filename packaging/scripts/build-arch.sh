#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
work=${1:-"$root/dist/arch"}

rm -rf "$work"
mkdir -p "$work"

"$root/packaging/scripts/make-tarball.sh" "$work" >/dev/null
cp "$root/packaging/arch/PKGBUILD" "$work/PKGBUILD"

cd "$work"
makepkg --noconfirm --nodeps

mkdir -p "$root/dist"
find "$work" -maxdepth 1 -name '*.pkg.tar.*' -exec cp -v {} "$root/dist/" \;
