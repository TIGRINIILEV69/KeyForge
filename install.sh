#!/bin/sh
set -eu
cd "$(dirname "$0")"

mkdir -p build
(
    cd build
    qmake6 ../keyforge.pro
    make -j4
)

data="${XDG_DATA_HOME:-$HOME/.local/share}"
install -Dm755 build/keyforge "$HOME/.local/bin/keyforge"
install -Dm644 assets/icon.svg "$data/icons/hicolor/scalable/apps/keyforge.svg"
cat > build/keyforge.desktop <<DESKTOP
[Desktop Entry]
Type=Application
Name=KeyForge
GenericName=Password Generator
Comment=Generate random passwords locally
Exec="$HOME/.local/bin/keyforge"
Icon=keyforge
Terminal=false
Categories=Utility;
Keywords=password;generator;random;security;
DESKTOP
install -Dm644 build/keyforge.desktop "$data/applications/keyforge.desktop"
if [ "${1:-}" = "--desktop" ]; then
    desktop=$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")
    install -Dm755 build/keyforge.desktop "$desktop/KeyForge.desktop"
fi
echo "Installed KeyForge in $HOME/.local/bin."
