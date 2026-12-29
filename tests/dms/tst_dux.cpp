#include "DmsTheme.h"
#include "duxfonts.h"

#include <QDirIterator>
#include <QFontDatabase>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickView>
#include <QSignalSpy>
#include <QTest>

static QStringList s_warnings;
static void collect(QtMsgType type, const QMessageLogContext &, const QString &msg)
{
    // Qt 6.12's note about a QML property named like one of its base type (ClippingRectangle.data, DDropdown.focusPolicy):
    // those names are the library's and Quickshell's.
    if (type != QtDebugMsg && type != QtInfoMsg && !msg.contains(QLatin1String("overrides a member of the base object")))
        s_warnings << msg;
}

class TstDux : public QObject {
    Q_OBJECT
private slots:
    // Files are compiled by their module name, so what a file imports has to be there too.
    void everyTypeLoads_data()
    {
        QTest::addColumn<QString>("module");
        QTest::addColumn<QString>("type");
        for (const QString module : {QStringLiteral("Common"), QStringLiteral("Widgets"), QStringLiteral("Settings")}) {
            QDirIterator it(QStringLiteral(":/qt/qml/qs/DCommon/") + module, {QStringLiteral("*.qml")});
            while (it.hasNext()) {
                it.next();
                QTest::addRow("%s/%s", qPrintable(module), qPrintable(it.fileName())) << module << it.filePath();
            }
        }
    }
    void everyTypeLoads()
    {
        QFETCH(QString, type);
        QQmlEngine engine;
        QQmlComponent c(&engine, QUrl(QStringLiteral("qrc") + type));
        if (c.isError())
            QFAIL(qPrintable(c.errorString()));
    }
    // edited() is what sends a change to the Core: typing says it, a value set by the program doesn't.
    void editedIsTheUsers_data()
    {
        QTest::addColumn<int>("echo");
        QTest::newRow("text") << 0;
        QTest::newRow("password") << 2;
    }
    void editedIsTheUsers()
    {
        QFETCH(int, echo);
        loom::DuxFontUrls fonts;
        QQmlEngine engine;
        engine.addUrlInterceptor(&fonts);
        loom::DmsTheme theme;
        engine.rootContext()->setContextProperty(QStringLiteral("loomTheme"), &theme);
        QQuickView view(&engine, nullptr);
        view.setSource(QUrl(QStringLiteral("qrc:/tst/LoomTextField.qml")));
        QVERIFY2(view.status() == QQuickView::Ready, qPrintable(view.errors().value(0).toString()));
        QQuickItem *field = view.rootObject();
        field->setProperty("echoMode", echo);
        QSignalSpy edited(field, SIGNAL(edited()));
        view.show();
        view.requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(&view));
        field->setProperty("text", QStringLiteral("from the Core"));
        QCOMPARE(edited.count(), 0);
        QMetaObject::invokeMethod(field, "focusAndSelect");
        QTest::keyClick(&view, Qt::Key_A);
        QCOMPARE(field->property("text").toString(), QStringLiteral("a"));
        QVERIFY(edited.count() > 0);
    }
    void gallery()
    {
        s_warnings.clear();
        auto *old = qInstallMessageHandler(collect);
        loom::DuxFontUrls fonts;
        QQmlEngine engine;
        engine.addUrlInterceptor(&fonts);
        loom::DmsTheme theme;
        engine.rootContext()->setContextProperty(QStringLiteral("loomTheme"), &theme);
        QQuickView view(&engine, nullptr);
        view.setSource(QUrl(QStringLiteral("qrc:/tst/Gallery.qml")));
        const bool ready = view.status() == QQuickView::Ready;
        view.show();
        QTest::qWait(600);
        QVariant ok;
        if (ready)
            QMetaObject::invokeMethod(view.rootObject(), "openMenu", Q_RETURN_ARG(QVariant, ok));
        QTest::qWait(600);
        const QString shot = qEnvironmentVariable("TST_DUX_SHOT");
        if (!shot.isEmpty())
            view.grabWindow().save(shot);
        qInstallMessageHandler(old);
        QVERIFY2(ready, qPrintable(s_warnings.join(QLatin1Char('\n'))));
        // A label's script never changes a control's height.
        QVariant uneven;
        QMetaObject::invokeMethod(view.rootObject(), "unevenHeights", Q_RETURN_ARG(QVariant, uneven));
        if (QFontDatabase::families(QFontDatabase::Korean).isEmpty())
            QWARN("no Korean font here: the label heights say nothing");
        QCOMPARE(uneven.toString(), QString());
        QVERIFY(QFontDatabase::families().contains(QStringLiteral("Google Sans Flex")));
        QVERIFY2(ok.toBool(), "the dropdown's menu didn't open");
        QVERIFY2(s_warnings.isEmpty(), qPrintable(s_warnings.join(QLatin1Char('\n'))));
    }
};

QTEST_MAIN(TstDux)
#include "tst_dux.moc"
