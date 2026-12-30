#!/bin/sh
# Build inside Debian 13 with its Qt libraries and dpkg-dev installed.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^VERSION = //p' keyforge.pro)
arch=$(dpkg-architecture -qDEB_HOST_ARCH)
out=$PWD/build/release
mkdir -p "$out"
work=$(mktemp -d "$PWD/build/debian-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
qmake6 "$@" ../../keyforge.pro CONFIG+=release
make -j4

root=debian/keyforge
mkdir -p "$root/DEBIAN"
install -Dm755 keyforge "$root/usr/bin/keyforge"
"$(dpkg-architecture -qDEB_HOST_GNU_TYPE)-strip" "$root/usr/bin/keyforge"
install -Dm644 ../../packaging/keyforge.desktop "$root/usr/share/applications/keyforge.desktop"
install -Dm644 ../../assets/icon.svg "$root/usr/share/icons/hicolor/scalable/apps/keyforge-mithril.svg"
install -Dm644 ../../assets/fonts/OFL.txt "$root/usr/share/doc/keyforge/Cinzel-OFL.txt"
install -Dm644 ../../README.md "$root/usr/share/doc/keyforge/README.md"
install -Dm644 ../../LICENSE "$root/usr/share/doc/keyforge/copyright"
echo "Source: keyforge" > debian/control
libs=$(dpkg-shlibdeps -O -e"$root/usr/bin/keyforge")
cat > "$root/DEBIAN/control" <<CONTROL
Package: keyforge
Version: $version-1
Architecture: $arch
Section: utils
Priority: optional
Maintainer: TIGRINIILEV69 <155578885+TIGRINIILEV69@users.noreply.github.com>
Depends: ${libs#shlibs:Depends=}, qt6-qpa-plugins, qt6-wayland, qt6-svg-plugins, qml6-module-qtcore, qml6-module-qtqml, qml6-module-qtqml-models, qml6-module-qtqml-workerscript, qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-templates, qml6-module-qtquick-window, qml6-module-qtquick-layouts, qml6-module-qtmultimedia, fonts-dejavu-core
Description: Offline desktop password generator
 Generate one or more passwords with selectable character sets.
 View exact combination counts and customize the interface.
CONTROL
dpkg-deb --build --root-owner-group "$root" "$out/keyforge_${version}-1_${arch}.deb"
