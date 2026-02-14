#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QSqlDatabase>
#include <QSqlError>
#include <QStandardPaths>
#include <QDir>
#include <QDebug>
#include "DatabaseManager.h"
#include "accountcreationcontroller.h"

void initDatabase() {
    QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (!QDir().exists(dataPath))
        QDir().mkpath(dataPath);
    QString dbPath = dataPath + "/mydb.db";
    QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName(dbPath);
    if (!db.open()) {
        qCritical() << "Failed to open database:" << db.lastError().text();
        qFatal("Database failed to open");
    } else {
        qDebug() << "Database opened at:" << dbPath;
    }
}

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Initialize database first
    initDatabase();

    // Create DatabaseManager instance
    DatabaseManager dbManager;

    QVariantMap testUser = dbManager.getUser(2);
    qDebug() << "C++ getUser result for userId=2:" << testUser;

    // Create AccountCreationController instance
    AccountCreationController accountController(&dbManager);

    QQmlApplicationEngine engine;

    // Expose both to QML
    engine.rootContext()->setContextProperty("dbManager", &dbManager);
    engine.rootContext()->setContextProperty("accountController", &accountController);

    QFile file(":/screens/home.qml");
    qDebug() << "Does home.qml exist in resources?" << file.exists();

    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
