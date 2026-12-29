QT += quick quickcontrols2 multimedia svg
CONFIG += c++17 link_pkgconfig
PKGCONFIG += libsodium
TARGET = keyforge

SOURCES += src/forge.cpp
CONFIG(keyforge_tests) {
    QT += testlib
    CONFIG += testcase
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
