QT += quick quickcontrols2 multimedia svg
!versionAtLeast(QT_VERSION, 6.8.0): error(KeyForge needs Qt 6.8 or newer. You can also use the Flatpak.)
VERSION = 1.0.2
DEFINES += KEYFORGE_VERSION=\\\"$$VERSION\\\"
CONFIG += c++17 link_pkgconfig
PKGCONFIG += libsodium gmpxx
TARGET = keyforge

SOURCES += src/forge.cpp
CONFIG(keyforge_tests) {
    QT += testlib
    CONFIG += testcase
    # Avoid copy relocations for QtTest's global state across Qt minor versions.
    linux: QMAKE_CXXFLAGS += -fPIC
    TARGET = tst_keyforge
    SOURCES += tests/tst_keyforge.cpp
} else {
    SOURCES += src/main.cpp
}
HEADERS += src/forge.h

bundle.files = $$files(qml/*.qml) $$files(assets/icons/*.svg) \
               assets/icon.svg assets/hammer.wav \
               assets/fonts/Cinzel.ttf assets/fonts/OFL.txt
bundle.base = $$PWD
bundle.prefix = /
RESOURCES += bundle
