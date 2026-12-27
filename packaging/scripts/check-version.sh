#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
version=$("$root/packaging/scripts/version.sh")
failed=0

check() {
    file=$1
    pattern=$2
    if ! grep -Eq "$pattern" "$root/$file"; then
        printf 'version mismatch: %s does not match %s\n' "$file" "$version" >&2
        failed=1
    fi
}

check debian/changelog "^mandown \\($version-1\\)"
check packaging/rpm/mandown.spec "^Version:[[:space:]]+$version$"
check packaging/arch/PKGBUILD "^pkgver=$version$"
check packaging/alpine/APKBUILD "^pkgver=$version$"

if [ "$failed" -ne 0 ]; then
    printf 'Update the packaging metadata for version %s\n' "$version" >&2
    exit 1
fi

printf 'packaging metadata matches version %s\n' "$version"
