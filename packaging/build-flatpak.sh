#!/bin/sh
# Build the native architecture using Flathub's KDE SDK, without root.
set -eu
cd "$(dirname "$0")/.."
app=io.github.tigriniilev69.KeyForge
branch=6.12
version=$(sed -n 's/^VERSION = //p' keyforge.pro)
arch=$(flatpak --default-arch)
mkdir -p build/release
work=$(mktemp -d "$PWD/build/flatpak-XXXXXXXX")
trap 'rm -rf "$work"' EXIT

# Keep the network fetch separate from the sandboxed build.
sodium=libsodium-1.0.23.tar.gz
if [ ! -f "build/$sodium" ]; then
    curl -fsSL "https://download.libsodium.org/libsodium/releases/$sodium" -o "$work/$sodium"
    mv "$work/$sodium" "build/$sodium"
fi
echo "7a43b97568d3a6b6dbfe1ccef8f13a7a0a04d8ec06499c0353014d5bfe47adf4  build/$sodium" | sha256sum -c -
mkdir "$work/src" "$work/src/sodium"
tar -xzf "build/$sodium" --strip-components=1 -C "$work/src/sodium"
cp -R src qml assets tests keyforge.pro packaging/keyforge.desktop "$work/src/"
flatpak build-init "$work/app" "$app" org.kde.Sdk org.kde.Platform "$branch"
flatpak build --bind-mount="/work=$work/src" --build-dir=/work "$work/app" sh -eu -c '
    cd sodium
    ./configure --disable-shared --enable-static --prefix=/work/deps
    make -j4
    make install
    install -Dm644 LICENSE /app/share/licenses/keyforge/libsodium.txt
    export PKG_CONFIG_PATH=/work/deps/lib/pkgconfig
    cd /work
    mkdir test build
    cd test
    qmake ../keyforge.pro CONFIG+=keyforge_tests
    make -j4
    QT_QUICK_BACKEND=software ./tst_keyforge
    cd ../build
    qmake ../keyforge.pro CONFIG+=release
    make -j4
    install -Dsm755 keyforge /app/bin/keyforge
'
share="$work/app/files/share"
install -Dm644 assets/icon.svg "$share/icons/hicolor/scalable/apps/$app.svg"
install -Dm644 assets/fonts/OFL.txt "$share/licenses/keyforge/Cinzel.txt"
install -Dm644 LICENSE "$share/licenses/keyforge/LICENSE"
mkdir -p "$share/applications"
sed "s/^Icon=.*/Icon=$app/" packaging/keyforge.desktop > "$share/applications/$app.desktop"
flatpak build-finish --command=keyforge --socket=wayland --socket=fallback-x11 \
    --share=ipc --socket=pulseaudio "$work/app"
flatpak build-export "$work/repo" "$work/app" stable
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo \
    "$work/repo" "build/release/KeyForge-$version-$arch.flatpak" "$app" stable
