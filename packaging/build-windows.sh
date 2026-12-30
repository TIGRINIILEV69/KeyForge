#!/usr/bin/env bash
# Run in the MSYS2 UCRT64 shell. The ZIP needs no MSYS2 installation at runtime.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ${MSYSTEM:-} != UCRT64 ]]; then
    echo "Use the MSYS2 UCRT64 shell. See docs/guide.md." >&2
    exit 1
fi

version=$(sed -n 's/^VERSION = //p' keyforge.pro)
name=KeyForge-$version-windows-x64
mkdir -p build/release
work=$(mktemp -d "$PWD/build/windows-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
dist=$work/$name
qt=$MINGW_PREFIX/share/qt6
mkdir -p "$work/app" "$work/test" "$dist/licenses"
(
    cd "$work/app"
    qmake6 ../../../keyforge.pro CONFIG+=release
    mingw32-make -j"${JOBS:-4}"
)
(
    cd "$work/test"
    qmake6 ../../../keyforge.pro CONFIG+=release CONFIG+=keyforge_tests
    mingw32-make -j"${JOBS:-4}"
)

cp "$work/app/KeyForge.exe" "$dist/"
printf '[Paths]\nPrefix=.\nPlugins=plugins\nQmlImports=qml\n' > "$dist/qt.conf"
# Use the native Windows audio backend to keep FFmpeg out of the bundle.
for plugin in platforms/qwindows imageformats/qsvg iconengines/qsvgicon multimedia/windowsmediaplugin; do
    install -Dm755 "$qt/plugins/$plugin.dll" "$dist/plugins/$plugin.dll"
done

# Copy only the imported Qt Quick modules, including the Basic controls style.
shopt -s nullglob
for module in QML QtCore QtMultimedia QtQml QtQml/{Models,WorkerScript} \
              QtQuick QtQuick/{Window,Layouts,Templates,Controls} \
              QtQuick/Controls/{impl,Basic,Basic/impl}; do
    source=$qt/qml/$module
    mkdir -p "$dist/qml/$module"
    cp "$source"/{qmldir,*.dll,*.qml,*.js} "$dist/qml/$module/"
done

# Walk imports of both the executable and loaded plugins. Only distribute
# dependencies from UCRT64. Windows supplies its own system libraries.
mapfile -t binaries < <(find "$dist" -name '*.dll' -o -name '*.exe')
libraries=()
while (( ${#binaries[@]} )); do
    imports=$(objdump -p "${binaries[@]}" | awk '/DLL Name:/ {sub(/\r$/, "", $3); print $3}' | sort -u)
    binaries=()
    for dll in $imports; do
        if [[ -f "$MINGW_PREFIX/bin/$dll" && ! -f "$dist/$dll" ]]; then
            cp "$MINGW_PREFIX/bin/$dll" "$dist/"
            libraries+=("$MINGW_PREFIX/bin/$dll")
            binaries+=("$dist/$dll")
        fi
    done
done

cp LICENSE "$dist/LICENSE.txt"
cp assets/fonts/OFL.txt "$dist/licenses/Cinzel.txt"
cp packaging/windows.txt "$dist/README.txt"
packages=$(pacman -Qqo "${libraries[@]}" "$qt/plugins/multimedia/windowsmediaplugin.dll" | sort -u)
for package in $packages; do
    pacman -Q "$package" >> "$dist/licenses/packages.txt"
    dir=$MINGW_PREFIX/share/licenses/${package#mingw-w64-ucrt-x86_64-}
    if [[ -d "$dir" ]]; then cp -R "$dir" "$dist/licenses/"; fi
done

# Run the tests against the staged modules, with the development tools off PATH.
cp "$work/test/tst_keyforge.exe" "$MINGW_PREFIX/bin/Qt6Test.dll" "$dist/"
cp "$qt/plugins/platforms/qoffscreen.dll" "$dist/plugins/platforms/"
(
    cd "$dist"
    unset QT_PLUGIN_PATH QML_IMPORT_PATH QML2_IMPORT_PATH
    # Qt can send console output to the Windows debugger on a hosted runner.
    # Write a test report outside the ZIP and echo it on success or failure.
    result=0
    PATH=/c/Windows/System32:/c/Windows QT_QUICK_BACKEND=software \
        ./tst_keyforge.exe -o ../tests.txt,txt || result=$?
    cat ../tests.txt
    exit "$result"
)
rm "$dist/tst_keyforge.exe" "$dist/Qt6Test.dll" "$dist/plugins/platforms/qoffscreen.dll"
(cd "$work" && zip -qr "$name.zip" "$name")
mv "$work/$name.zip" build/release/
echo "Created build/release/$name.zip"
