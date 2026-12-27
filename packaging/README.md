# Packaging

The project name is `mandown`; the installed command is `mdn`.

| Target                              | Directory           | Output        |
| ----------------------------------- | ------------------- | ------------- |
| Debian, Ubuntu                      | `debian/`           | `.deb`        |
| Fedora, openSUSE, RHEL              | `packaging/rpm/`    | `.rpm`        |
| Arch Linux                          | `packaging/arch/`   | `.pkg.tar.*`  |
| Alpine Linux                        | `packaging/alpine/` | `.apk`        |
| macOS                               | `packaging/macos/`  | `.dmg`        |

All packages install the `mdn` binary.  The example configuration `mdnrc`
and the README are installed as documentation.  The markdown library is
statically linked into `mdn`; no `libmandown` library or development headers
are installed.  The macOS DMG additionally bundles the non-system libraries
so the image is relocatable.  Release packages are stripped and do not
include debug-symbol packages.
The static library, shared library and header are not packaged: the shared
library currently has no SONAME, so it is not suitable for a distribution
package as-is.  Use `make install-lib` if you need those files.

## Version bumps

The upstream version lives in `parser/markdown.h` (`MANDOWN_VERSION`).  A
release also needs the same version in:

- `debian/changelog` (as `mandown (<version>-1)`)
- `packaging/rpm/mandown.spec`
- `packaging/arch/PKGBUILD`
- `packaging/alpine/APKBUILD`

Run `packaging/scripts/check-version.sh` to verify that all of them agree.
CI runs the same check before building.

## Debian and Ubuntu

Build dependencies are listed in `debian/control`.  On a Debian or Ubuntu
system:

```sh
sudo apt-get install build-essential debhelper fakeroot gperf \
    libconfig-dev libncurses-dev libxml2-dev pkg-config
dpkg-buildpackage -us -uc -b
```

The `.deb`, `.buildinfo` and `.changes` files are written to the parent
directory.  To build a source package as well, create the upstream tarball
first and use `dpkg-buildpackage -us -uc -S`:

```sh
./packaging/scripts/make-orig-tarball.sh
mv dist/mandown_*.orig.tar.gz ..
dpkg-buildpackage -us -uc -S
```

`debian/watch` points at the GitHub tags.  Tag releases as `v<version>` so
that `uscan` and the release workflow can find them.

## Fedora, openSUSE and RHEL

The spec builds the command-line program only.  On Fedora:

```sh
sudo dnf install gcc make gperf rpm-build \
    ncurses-devel libxml2-devel libconfig-devel
./packaging/scripts/build-rpm.sh
```

On openSUSE:

```sh
sudo zypper refresh
sudo zypper install gcc make gperf rpm-build \
    ncurses-devel libxml2-devel libconfig-devel
./packaging/scripts/build-rpm.sh
```

On openSUSE Tumbleweed, remove `busybox-gawk` first if `zypper` reports a
conflict with the `gawk` required by `rpm-build`:

```sh
sudo zypper remove busybox-gawk
```

RPMs are written to `dist/`.  The spec uses `%autosetup`, so the tarball
created by the script is placed in `dist/rpm/SOURCES` automatically.

## Arch Linux

`makepkg` must not run as root.  Install the build tools as your normal
user, then run the helper:

```sh
sudo pacman -S --needed base-devel gperf ncurses libxml2 libconfig pkgconf
./packaging/scripts/build-arch.sh
```

The package is written to `dist/`.  The PKGBUILD expects the source tarball
next to it, which the helper script provides.  `sha256sums` is set to `SKIP`
because the tarball is generated locally; replace it with a real checksum
before publishing to the AUR.

## Alpine Linux

`abuild` must not run as root.  Install the Alpine SDK and run the helper as
a normal user:

```sh
sudo apk add alpine-sdk gperf ncurses-dev libxml2-dev libconfig-dev pkgconf
./packaging/scripts/build-alpine.sh
```

The helper generates a signing key on first use, runs `abuild checksum`,
builds the package and its `-doc` subpackage, and copies the resulting
packages to `dist/`.  It does not create a signed repository index, so the
generated signing key does not need to be installed in `/etc/apk/keys`.

## macOS

Build the DMG on macOS with the Homebrew dependencies:

```sh
brew install pkg-config gperf libconfig libxml2 ncurses dylibbundler
./packaging/scripts/build-macos-dmg.sh
```

The image contains `mandown/bin/mdn`, `mandown/lib/mandown/*.dylib`, the
documentation, and an `install.sh`.  `dylibbundler` copies the Homebrew
libraries into the image and rewrites their install names, so the result is
relocatable.  The binary is ad-hoc signed but not notarized.

## GitHub Actions

`.github/workflows/packages.yml` builds packages for:

- Debian bookworm and trixie
- Ubuntu 22.04 and 24.04
- Fedora (latest and 43)
- openSUSE Leap 15.6 and Tumbleweed
- Arch Linux
- Alpine (latest and 3.22)
- macOS 15 (arm64 and x86_64)

On every push and pull request the packages are uploaded as workflow
artifacts.  Pushing a tag such as `v1.16.0` publishes the installable
packages and source archives to the GitHub release.  Debug-symbol packages
are excluded from release assets.  The matrix builds on `x86_64` runners;
build on a native arm64 runner if you need arm64 packages.
