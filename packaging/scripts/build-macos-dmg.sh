#!/bin/sh
set -eu

unset CDPATH

root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
version=$("$root/packaging/scripts/version.sh")
arch=${1:-$(uname -m)}
outdir=${2:-"$root/dist"}
work="$root/dist/macos-$arch"

case "$arch" in
    arm64|x86_64) ;;
    *)
        echo "build-macos-dmg.sh: unsupported architecture: $arch" >&2
        exit 1
        ;;
esac

if ! command -v hdiutil >/dev/null 2>&1; then
    echo "build-macos-dmg.sh: hdiutil is required; run this on macOS" >&2
    exit 1
fi

# Make Homebrew dependencies discoverable when building locally.  In CI the
# same paths are found through pkg-config after `brew install`.
if command -v brew >/dev/null 2>&1; then
    for formula in libxml2 libconfig ncurses; do
        prefix=$(brew --prefix "$formula" 2>/dev/null || true)
        [ -n "$prefix" ] && \
            PKG_CONFIG_PATH="$prefix/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
    done
    export PKG_CONFIG_PATH
fi

make -C "$root" clean >/dev/null 2>&1 || true
make -C "$root" CONFIGDIR="$work/config"

stage="$work/stage/mandown"
rm -rf "$work/stage"
mkdir -p "$stage/bin" "$stage/lib/mandown" "$stage/share/doc/mandown"
cp "$root/mdn" "$stage/bin/mdn"
cp "$root/README.md" "$root/mdnrc" "$root/LICENSE" "$root/sample.md" \
    "$stage/share/doc/mandown/"
cp "$root/packaging/macos/install.sh" "$stage/install.sh"
cp "$root/packaging/macos/INSTALL.txt" "$stage/INSTALL.txt"
chmod +x "$stage/install.sh"

if ! command -v dylibbundler >/dev/null 2>&1; then
    echo "build-macos-dmg.sh: dylibbundler is required (brew install dylibbundler)" >&2
    exit 1
fi

dylibbundler -od -b -x "$stage/bin/mdn" -d "$stage/lib/mandown" \
    -p "@executable_path/../lib/mandown"

if ! command -v strip >/dev/null 2>&1; then
    echo "build-macos-dmg.sh: strip is required (Xcode command line tools)" >&2
    exit 1
fi

strip -S -x "$stage/bin/mdn"
find "$stage/lib/mandown" -type f -name '*.dylib' \
    -exec strip -S -x {} \;

if command -v codesign >/dev/null 2>&1; then
    codesign --force --sign - "$stage/bin/mdn"
    find "$stage/lib/mandown" -type f -name '*.dylib' \
        -exec codesign --force --sign - {} \;
fi

mkdir -p "$outdir"
dmg="$outdir/mandown-$version-macos-$arch.dmg"
rm -f "$dmg"
hdiutil create -volname "mandown $version" -srcfolder "$work/stage" \
    -ov -format UDZO "$dmg"
printf '%s\n' "$dmg"
