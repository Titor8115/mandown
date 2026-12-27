#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
topdir=${RPM_TOPDIR:-"$root/dist/rpm"}

mkdir -p "$topdir/BUILD" "$topdir/BUILDROOT" "$topdir/RPMS" \
    "$topdir/SOURCES" "$topdir/SRPMS" "$topdir/tmp"

"$root/packaging/scripts/make-tarball.sh" "$topdir/SOURCES" >/dev/null

rpmbuild -bb "$root/packaging/rpm/mandown.spec" \
    --define "_topdir $topdir" \
    --define "_sourcedir $topdir/SOURCES" \
    --define "_tmppath $topdir/tmp"

mkdir -p "$root/dist"
find "$topdir/RPMS" -name '*.rpm' -exec cp -v {} "$root/dist/" \;
