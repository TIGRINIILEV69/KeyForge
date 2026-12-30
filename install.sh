#!/bin/sh
set -eu
cd "$(dirname "$0")"

case "${1:-}" in
    ""|--desktop) ;;
    -h|--help) echo "Usage: ./install.sh [--desktop]"; exit 0 ;;
    *) echo "Usage: ./install.sh [--desktop]" >&2; exit 2 ;;
esac

fail() {
    echo "$1 See docs/guide.md for Linux dependencies or install the Flatpak." >&2
    exit 1
}

for tool in make pkg-config; do
    command -v "$tool" >/dev/null || fail "Missing $tool."
done
pkg-config --exists libsodium gmpxx || fail "Missing libsodium or GMP C++ development files."
qmake=
for candidate in "${QMAKE:-qmake6}" qmake-qt6 qmake; do
    case "$("$candidate" -query QT_VERSION 2>/dev/null || true)" in
        6.*) qmake=$candidate; break ;;
    esac
done
[ -n "$qmake" ] || fail "Missing Qt 6 qmake."
qml=$("$qmake" -query QT_INSTALL_QML)
plugins=$("$qmake" -query QT_INSTALL_PLUGINS)
[ -f "$plugins/imageformats/libqsvg.so" ] || fail "Missing Qt 6 SVG image plugin."
for module in QtCore QtMultimedia QtQuick QtQuick/Controls/Basic QtQuick/Templates QtQml/WorkerScript; do
    [ -f "$qml/$module/qmldir" ] || fail "Missing Qt 6 module $module."
done

mkdir -p build
(
    cd build
    "$qmake" ../keyforge.pro
    make -j"${JOBS:-4}"
)

data="${XDG_DATA_HOME:-$HOME/.local/share}"
install -Dm755 build/keyforge "$HOME/.local/bin/keyforge"
icons="$data/icons/hicolor/scalable/apps"
install -Dm644 assets/icon.svg "$icons/keyforge.svg"
# Use a distinct lookup name so desktop shells drop the cached gold icon.
ln -sfn keyforge.svg "$icons/keyforge-mithril.svg"
touch "$data/icons/hicolor"

# Desktop launchers need an absolute executable path, even when ~/.local/bin
# is missing from the desktop session's PATH.
executable=$(printf '%s' "$HOME/.local/bin/keyforge" | sed 's/\\/\\\\\\\\/g; s/["$`]/\\\\&/g; s/%/%%/g')
while IFS= read -r line; do
    case "$line" in
        Exec=*) printf 'Exec="%s"\n' "$executable" ;;
        *) printf '%s\n' "$line" ;;
    esac
done < packaging/keyforge.desktop > build/keyforge.desktop
install -Dm644 build/keyforge.desktop "$data/applications/keyforge.desktop"
if [ "${1:-}" = "--desktop" ]; then
    desktop=$(xdg-user-dir DESKTOP 2>/dev/null || true)
    if [ -z "$desktop" ] || [ "$desktop" = "$HOME" ]; then
        desktop="$HOME/Desktop"
    fi
    install -Dm755 build/keyforge.desktop "$desktop/KeyForge.desktop"
fi
echo "Installed KeyForge in $HOME/.local/bin."
