#include "../src/forge.h"

#include <QAudioDevice>
#include <QClipboard>
#include <QMimeData>
#include <QMediaDevices>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QSettings>
#include <QSoundEffect>
#include <QTemporaryDir>
#include <QTest>
#include <sodium.h>

class TestKeyForge : public QObject
{
    Q_OBJECT

    Forge forge;
    QQmlApplicationEngine engine;
    QQuickWindow *window = nullptr;

    QQuickItem *item(const QString &name, QQuickItem *parent = nullptr)
    {
        if (!parent)
            parent = window->contentItem();
        for (auto *child : parent->childItems()) {
            if (child->objectName() == name)
                return child;
            if (auto *found = item(name, child))
                return found;
        }
        return nullptr;
    }

    void click(const QString &name, double x = 0.5)
    {
        auto *button = item(name);
        QVERIFY2(button && button->isVisible(), qPrintable(name));
        const auto position = button->mapToScene({button->width() * x, button->height() / 2});
        QTest::mouseClick(window, Qt::LeftButton, {}, position.toPoint());
        QCoreApplication::processEvents();
    }

    void capture(const QString &name, QQuickWindow *target = nullptr)
    {
        if (qEnvironmentVariableIsSet("KEYFORGE_SHOTS")) {
            QTest::qWait(50);
            QVERIFY((target ? target : window)->grabWindow().save(name + ".png"));
        }
    }

    QStringList passwords() const
    {
        return window->property("passwords").toStringList();
    }

    void loadWindow()
    {
        engine.setInitialProperties({{"forge", QVariant::fromValue(&forge)}});
        engine.load(QUrl("qrc:/qml/Main.qml"));
        QCOMPARE(engine.rootObjects().size(), 1);
        window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
    }

private slots:
    void initTestCase()
    {
        qApp->setOrganizationName("KeyForgeTests");
        QQuickStyle::setStyle("Basic");
        QVERIFY(sodium_init() >= 0);
        loadWindow();
    }

    void generator()
    {
        for (int mask = 1; mask <= 15; ++mask) {
            int lastBits = 0;
            for (int len = 4; len <= 64; ++len) {
                const auto bits = forge.bits(len, mask);
                QVERIFY(bits > lastBits);
                lastBits = bits;
                const auto batch = forge.generate(len, 20, mask);
                QCOMPARE(batch.size(), 20);
                for (const QString &pwd : batch) {
                    QCOMPARE(pwd.size(), len);
                    int seen = 0;
                    for (auto c : pwd) {
                        QVERIFY(c.unicode() >= 33 && c.unicode() <= 126);
                        seen |= c.isUpper() ? 1 : c.isLower() ? 2 : c.isDigit() ? 4 : 8;
                    }
                    QCOMPARE(seen, mask);
                }
            }
        }
        QCOMPARE(forge.bits(4, 15), 22);
        QCOMPARE(forge.bits(64, 8), 320);
        QCOMPARE(forge.bits(20, 4), 66);
        QCOMPARE(forge.bits(20, 15), 130);
        QVERIFY(forge.generate(4, 1, 0).isEmpty());
        QVERIFY(forge.generate(3, 10, 15).isEmpty());
        QVERIFY(forge.generate(64, 21, 2).isEmpty());
        QVERIFY(forge.generate(65, 1, 1).isEmpty());
    }

    void open()
    {
        QCOMPARE(passwords().size(), 1);
        QCOMPARE(passwords().first().size(), 20);
        auto *icon = item("brandIcon");
        QVERIFY(icon);
        const auto source = qmlContext(icon)->resolvedUrl(icon->property("source").toUrl());
        QCOMPARE(source, QUrl("qrc:/assets/icon.svg"));
        QVERIFY(icon->implicitWidth() > 0);
        capture("main");
    }

    void combinations()
    {
        QCOMPARE(forge.combinations(4, 4), "10000");
        QCOMPARE(forge.combinations(4, 15), "5191680");
        QCOMPARE(forge.combinations(5, 15), "1220044800");
        QCOMPARE(forge.combinations(64, 4), "1" + QString(64, '0'));
        QCOMPARE(forge.combinations(64, 15),
                 "190483697572388303266564956214666166490947007084756988225882516556"
                 "3086299050958007618573301455612162938463117193712736539770880");
        QCOMPARE(forge.combinations(4, 0), "0");
        QCOMPARE(forge.combinations(65, 15), "0");
        QCOMPARE(forge.bits(4, 0), 0);

        auto *count = item("combinations");
        QVERIFY(count);
        const auto initial = passwords();
        QCOMPARE(count->property("compact").toString(), QStringLiteral("2.59 × 10³⁹"));
        click("combinations");
        auto *exact = item("exactCombinations");
        QVERIFY(exact && exact->isVisible());
        QCOMPARE(exact->property("text").toString().remove(' '),
                 "2585908648140078948280078326668093030400");
        capture("combinations");
        QTest::keyClick(window, Qt::Key_G, Qt::ControlModifier);
        QTest::keyClick(window, Qt::Key_Escape);
        QCOMPARE(passwords(), initial);

        click("LengthSlider", 0.995);
        QCOMPARE(count->property("compact").toString(), QStringLiteral("1.90 × 10¹²⁶"));
        click("combinations");
        capture("combinations-max");
        QVERIFY(exact->property("contentWidth").toDouble() <= exact->width());
        QTest::keyClick(window, Qt::Key_Escape);
        click("LengthSlider", 0.005);
        click("Uppercase");
        click("Lowercase");
        click("Symbols");
        QCOMPARE(count->property("compact").toString(), "10,000");
        click("QuantityStep", 0.9);
        QCOMPARE(count->property("compact").toString(), "10,000");
        delete window;
        loadWindow();
    }

    void mithrilPreset()
    {
        const auto batch = passwords();
        const QColor mithril("#3cdff5");
        click("paletteButton");
        click("colorMithril");
        QTest::keyClick(window, Qt::Key_Escape);
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), mithril);
        QCOMPARE(item("copy")->property("ink").value<QColor>(), QColor(Qt::black));
        QCOMPARE(passwords(), batch);
        capture("mithril-preset");
        delete window;
        loadWindow();
        QCOMPARE(item("copy")->property("accent").value<QColor>(), mithril);
        click("paletteButton");
        click("resetColor");
        QTest::keyClick(window, Qt::Key_Escape);
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), QColor("#e90c26"));
    }

    void effects()
    {
        auto *sound = window->findChild<QSoundEffect *>("clang");
        const bool audio = !QMediaDevices::audioOutputs().isEmpty();
        QCOMPARE(sound != nullptr, audio);
        if (audio) {
            sound->setVolume(0);
            QTRY_COMPARE(sound->status(), QSoundEffect::Ready);
        } else {
            qInfo("Testing silent generation without an audio output");
        }
        const auto initial = passwords();
        click("hammer");
        QVERIFY(passwords() != initial);
        if (audio)
            QVERIFY(sound->isPlaying());
        QTRY_VERIFY(item("sparks")->property("elapsed").toDouble() > 0);
        QTest::qWait(65);
        capture("strike");
        click("hammer");
        click("sound");
        QVERIFY(!sound || !sound->isPlaying());
        click("hammer");
        QVERIFY(!sound || !sound->isPlaying());
        click("sound");
        QTRY_VERIFY(item("sparks")->property("elapsed").toDouble() >= 0.8);
    }

    void smallWindow()
    {
        const auto initialSize = window->size();
        window->resize(350, 420);
        QTRY_COMPARE(window->size(), QSize(350, 420));
        auto inside = [this](const QString &name) {
            auto *control = item(name);
            return control && control->isVisible()
                && QRectF(QPointF(), window->size()).contains(control->mapRectToScene(control->boundingRect()));
        };
        QTRY_VERIFY(inside("Symbols"));
        QVERIFY(inside("brandIcon"));
        capture("compact");
        click("tier");
        QTRY_VERIFY(inside("chooseCopper") && inside("chooseEbony"));
        capture("compact-tiers");
        QTest::keyClick(window, Qt::Key_Escape);
        click("combinations");
        QTRY_VERIFY(inside("exactCombinations"));
        QTest::keyClick(window, Qt::Key_Escape);
        click("paletteButton");
        QTRY_VERIFY(inside("hexColor") && inside("moreColors"));
        click("moreColors");
        QTRY_VERIFY(inside("colorPicker") && inside("colorInput"));
        capture("compact-editor");
        QTest::keyClick(window, Qt::Key_Escape);
        window->resize(initialSize);
        QTRY_COMPARE(window->size(), initialSize);
    }

    void resizeResults()
    {
        const auto initialSize = window->size();
        QVERIFY(window->maximumWidth() >= 3840);
        QVERIFY(window->maximumHeight() >= 2160);
        window->resize(520, 627);
        auto *results = item("results");
        QVERIFY(results);
        QTRY_COMPARE(results->height(), 98);
        click("QuantitySlider", 0.995);
        const auto batch = passwords();
        QCOMPARE(batch.size(), 20);
        QTRY_VERIFY(item("password1"));
        const auto rowHeight = item("password1")->height();
        const auto top = results->mapToScene({0, 0});
        const auto hammer = item("hammer")->mapRectToScene(item("hammer")->boundingRect());
        const auto slider = item("LengthSlider")->mapRectToScene(item("LengthSlider")->boundingRect());
        const auto extra = 6 * rowHeight;
        window->resize(520, 627 + extra);
        QTRY_COMPARE(results->height(), 98 + extra);
        QCOMPARE(results->mapToScene({0, 0}), top);
        QCOMPARE(item("hammer")->mapRectToScene(item("hammer")->boundingRect()), hammer.translated(0, extra));
        QCOMPARE(item("LengthSlider")->mapRectToScene(item("LengthSlider")->boundingRect()), slider.translated(0, extra));
        QTRY_VERIFY(item("password7"));
        QCOMPARE(item("password7")->height(), rowHeight);
        QCOMPARE(item("password7")->mapToItem(results, {0, rowHeight}).y(), results->height());
        QCOMPARE(passwords(), batch);
        click("copyRow7");
        QCOMPARE(QGuiApplication::clipboard()->text(), batch[7]);
        capture("tall");

        window->resize(1920, 1020);
        QTRY_COMPARE(results->height(), 491);
        QVERIFY(results->width() > 432);
        auto *icon = item("brandIcon");
        QCOMPARE(icon->mapRectToScene(icon->boundingRect()).size(), icon->size());
        QCOMPARE(passwords(), batch);
        click("LengthSlider", 0.995);
        QTRY_VERIFY(item("password9"));
        QVERIFY(item("password9")->property("contentWidth").toDouble() <= item("password9")->width());
        capture("maximized-batch");
        click("QuantitySlider", 0.005);
        QTRY_COMPARE(item("password0")->height(), results->height());
        click("tier");
        click("chooseMithril");
        capture("maximized");
        delete window;
        loadWindow();
        QCOMPARE(window->size(), initialSize);
    }

    void tiers()
    {
        QStringList names = {"Copper", "Bronze", "Iron", "Steel", "Silver", "Gold",
                             "Platinum", "Titanium", "Black-steel", "Mithril",
                             "Orichalcum", "Adamantite", "Ebony"};
        for (int rank = 0; rank < names.size(); ++rank) {
            click("tier");
            if (rank == 0)
                capture("metals");
            if (names.value(rank - 1) == "Black-steel")
                capture("black-steel-menu");
            click("choose" + names[rank]);
            QCOMPARE(item("strength")->property("rank").toInt(), rank);
            auto *count = item("combinations");
            QVERIFY(count->mapToScene({count->width(), 0}).x() < item("visibility")->mapToScene({0, 0}).x());
            capture(names[rank].toLower());
        }
    }

    void colors()
    {
        const auto batch = passwords();
        const QColor red("#e90c26");
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), red);
        click("paletteButton");
        capture("palette");
        click("colorGold");
        QCOMPARE(item("hammer")->property("ink").value<QColor>(), QColor(Qt::black));
        QCOMPARE(item("copy")->property("accent").value<QColor>(), QColor("#ffbf00"));
        capture("gold-preset");
        click("hexColor");
        QTest::keyClick(window, Qt::Key_A, Qt::ControlModifier);
        for (auto key : {Qt::Key_0, Qt::Key_1, Qt::Key_6, Qt::Key_2, Qt::Key_A, Qt::Key_E})
            QTest::keyClick(window, key);
        QTest::keyClick(window, Qt::Key_Return);
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), QColor("#0162ae"));
        QCOMPARE(item("hammer")->property("ink").value<QColor>(), QColor(Qt::white));
        capture("custom");
        click("paletteButton");
        click("resetColor");
        QTest::keyClick(window, Qt::Key_Escape);
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), red);
        QCOMPARE(passwords(), batch);
    }

    void controls()
    {
        click("tier");
        click("chooseEbony");
        click("LengthStep", 0.9);
        QCOMPARE(passwords().first().size(), 31);
        click("LengthStep", 0.1);
        QCOMPARE(passwords().first().size(), 30);
        click("Symbols");
        click("Uppercase");
        click("Lowercase");
        click("Numbers");
        QCOMPARE(window->property("groups").toInt(), 4);
        QVERIFY(item("Numbers")->property("checked").toBool());
        QVERIFY(!item("Symbols")->property("checked").toBool());
        capture("numbers");
        click("Symbols");
        click("Uppercase");
        click("Lowercase");
        QCOMPARE(window->property("groups").toInt(), 15);
        click("LengthSlider", 0.995);
        QCOMPARE(passwords().first().size(), 64);
        click("QuantityStep", 0.9);
        QCOMPARE(passwords().size(), 2);
        click("QuantitySlider", 0.995);
        QCOMPARE(passwords().size(), 20);
        QTRY_VERIFY(item("password1"));
        QVERIFY(item("password1")->property("contentHeight").toDouble() <= item("password1")->height());
        capture("batch");
        const auto batch = passwords();
        click("visibility");
        QCOMPARE(passwords(), batch);
        QVERIFY(item("password0")->property("text").toString() == QString(64, QChar(0x2022)));
        click("copyRow1");
        QCOMPARE(QGuiApplication::clipboard()->text(), batch[1]);
        click("copy");
        QCOMPARE(QGuiApplication::clipboard()->text(), batch.join('\n'));
        const auto *data = QGuiApplication::clipboard()->mimeData();
#ifdef Q_OS_WIN
        QCOMPARE(data->data("application/x-qt-windows-mime;value=\"ExcludeClipboardContentFromMonitorProcessing\""), "1");
#else
        QCOMPARE(data->data("application/x-kde-passwordManagerHint"), "secret");
#endif
        capture("hidden");
        click("visibility");
        click("QuantitySlider", 0.005);
        QCOMPARE(passwords().size(), 1);
    }

    void keyboard()
    {
        click("LengthStep");
        QTest::keyClick(window, Qt::Key_A, Qt::ControlModifier);
        QTest::keyClick(window, Qt::Key_2);
        QTest::keyClick(window, Qt::Key_4);
        QTest::keyClick(window, Qt::Key_Return);
        QCOMPARE(passwords().first().size(), 24);
        click("visibility");
        const auto initial = passwords();
        QTest::keyClick(window, Qt::Key_G, Qt::ControlModifier);
        QVERIFY(initial != passwords());
        QTest::keyClick(window, Qt::Key_C, Qt::ControlModifier);
        QCOMPARE(QGuiApplication::clipboard()->text(), passwords().first());
    }

    void pickerAndPersistence()
    {
        const auto initial = passwords();
        click("paletteButton");
        click("moreColors");
        auto *dialog = window->findChild<QObject *>("colorDialog");
        QVERIFY(dialog);
        QTRY_VERIFY_WITH_TIMEOUT(dialog->property("visible").toBool(), 1000);
        auto *pickerWindow = qobject_cast<QQuickWindow *>(QGuiApplication::focusWindow());
        QVERIFY(pickerWindow);
        auto *picker = item("colorPicker", pickerWindow->contentItem());
        QVERIFY(picker && picker->isVisible());
        capture("color-dialog", pickerWindow);
        auto *dropper = item("eyeDropperButton", pickerWindow->contentItem());
        QVERIFY(!dropper || !dropper->isVisible());
        const auto original = item("hammer")->property("accent").value<QColor>();
        const auto point = picker->mapToScene({picker->width() * 0.3, picker->height() * 0.7});
        QTest::mouseClick(pickerWindow, Qt::LeftButton, {}, point.toPoint());
        QTRY_VERIFY(dialog->property("selectedColor").value<QColor>().rgb() != original.rgb());
        QTest::keyClick(pickerWindow, Qt::Key_G, Qt::ControlModifier);
        QCOMPARE(passwords(), initial);
        QVERIFY(QMetaObject::invokeMethod(dialog, "reject"));
        QTRY_VERIFY(!dialog->property("visible").toBool());
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), original);
        click("paletteButton");
        click("moreColors");
        QTRY_VERIFY(dialog->property("visible").toBool());
        QCOMPARE(dialog->property("selectedColor").value<QColor>().rgb(), original.rgb());
        auto *format = item("colorFormat");
        QVERIFY(format);
        const QStringList values = {"#FF0000", "0, 255, 0", "240, 100, 100", "300, 100, 50"};
        const QList<QColor> expected = {Qt::red, Qt::green, Qt::blue, Qt::magenta};
        for (int i = 0; i < values.size(); ++i) {
            QVERIFY(format->setProperty("currentIndex", i));
            click("colorInput");
            QGuiApplication::clipboard()->setText(values[i]);
            QTest::keyClick(window, Qt::Key_A, Qt::ControlModifier);
            QTest::keyClick(window, Qt::Key_V, Qt::ControlModifier);
            QTest::keyClick(window, Qt::Key_Tab);
            QCOMPARE(dialog->property("selectedColor").value<QColor>().rgb(), expected[i].rgb());
        }
        const QColor custom("#014274");
        QVERIFY(dialog->setProperty("selectedColor", custom));
        QVERIFY(QMetaObject::invokeMethod(dialog, "accept"));
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), custom);
        delete window;
        loadWindow();
        QCOMPARE(item("hammer")->property("accent").value<QColor>(), custom);
        QCOMPARE(item("copy")->property("accent").value<QColor>(), custom);
    }

    void previousPalette()
    {
        const QColor oldRed("#ce2935");
        const QColor custom("#025460");
        for (const auto &color : {oldRed, custom}) {
            delete window;
            QSettings settings;
            settings.remove("paletteVersion");
            settings.setValue("buttonColor", color);
            settings.sync();
            loadWindow();
            QCOMPARE(item("hammer")->property("accent").value<QColor>(),
                     color == oldRed ? QColor("#e90c26") : custom);
        }
    }
};

int main(int argc, char **argv)
{
    // Keep tests away from the desktop clipboard and real preferences.
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QTemporaryDir config;
    if (!config.isValid())
        return 1;
    qputenv("XDG_CONFIG_HOME", config.path().toLocal8Bit());
#ifdef Q_OS_WIN
    // Native Windows settings live in the registry and ignore XDG_CONFIG_HOME.
    QSettings::setDefaultFormat(QSettings::IniFormat);
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, config.path());
#endif
    QCoreApplication::setAttribute(Qt::AA_DontUseNativeDialogs);
    QGuiApplication app(argc, argv);
    TestKeyForge tests;
    return QTest::qExec(&tests, argc, argv);
}
#include "tst_keyforge.moc"
