#include "forge.h"

#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <sodium.h>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName("KeyForge");
    app.setOrganizationName("KeyForge");
    app.setDesktopFileName("keyforge");
    app.setWindowIcon(QIcon(":/assets/icon.svg"));
    QQuickStyle::setStyle("Basic");

    if (sodium_init() < 0) {
        qCritical("Unable to initialize the password generator.");
        return 1;
    }

    Forge forge;
    QQmlApplicationEngine engine;
    engine.setInitialProperties({{"forge", QVariant::fromValue(&forge)}});
    engine.load(QUrl("qrc:/qml/Main.qml"));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
