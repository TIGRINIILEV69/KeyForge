#include "forge.h"

#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>
#include <sodium.h>

int main(int argc, char **argv)
{
    // The entire UI can render on the CPU, including the sparks and color field.
    // This also supports desktops where Qt cannot create an OpenGL context.
    if (!qEnvironmentVariableIsSet("QT_QUICK_BACKEND") && !qEnvironmentVariableIsSet("QSG_RHI_BACKEND"))
        QQuickWindow::setGraphicsApi(QSGRendererInterface::Software);

    QGuiApplication app(argc, argv);
    app.setApplicationName("KeyForge");
    app.setOrganizationName("KeyForge");
    app.setApplicationVersion(KEYFORGE_VERSION);
    app.setDesktopFileName(qEnvironmentVariable("FLATPAK_ID", "keyforge"));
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
