#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
work=${1:-"$root/dist/alpine"}

rm -rf "$work"
mkdir -p "$work"

"$root/packaging/scripts/make-tarball.sh" "$work" >/dev/null
cp "$root/packaging/alpine/APKBUILD" "$work/APKBUILD"

cd "$work"
packages="$work/packages"
rm -rf "$packages"
mkdir -p "$packages"
if [ ! -f "$HOME/.abuild/abuild.conf" ] && \
   [ ! -f "${XDG_CONFIG_HOME:-$HOME/.config}/abuild/abuild.conf" ]; then
    abuild-keygen -a -n
fi
abuild -P "$packages" checksum
# Build and package without updating a repository index.  Index creation
# requires the generated public key to be installed in /etc/apk/keys, which
# is not appropriate for a throw-away CI signing key.  Dependencies are
# expected to be installed by the caller.
abuild -P "$packages" -d fetch unpack prepare build rootpkg

mkdir -p "$root/dist"
find "$packages" -name 'mandown-*.apk' -exec cp -v {} "$root/dist/" \;
