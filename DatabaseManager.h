#ifndef DATABASEMANAGER_H
#define DATABASEMANAGER_H

#include <QObject>
#include <QtSql>

class DatabaseManager : public QObject
{
    Q_OBJECT

public:
    explicit DatabaseManager(QObject *parent = nullptr);  // constructor

    Q_INVOKABLE bool openDatabase(const QString &dbPath);
    Q_INVOKABLE void closeDatabase();
    Q_INVOKABLE bool testConnection();

    Q_INVOKABLE bool createUser(const QString &firstName,
                                const QString &lastName,
                                const QString &email,
                                const QString &password,
                                const QString &role);

    Q_INVOKABLE int loginUser(const QString &email, const QString &password);
    Q_INVOKABLE QVariantMap getUser(int userId);
    Q_INVOKABLE bool updateUser(int userId,
                                const QString& firstname,
                                const QString& lastname,
                                const QString& email,
                                const QString& oldPassword = QString(),
                                const QString& newPassword = QString());
    Q_INVOKABLE bool deleteUser(int userId);

    Q_INVOKABLE QVariantList getUserAccounts(int userId);
    Q_INVOKABLE QVariantMap getAccountById(int accountId);
    Q_INVOKABLE QVariantList getUserAccountsByType(int userId, const QString &accountType);
    Q_INVOKABLE bool updateAccount(int accountId,
                                   const QString& accountName,
                                   double dailyLimit);
    Q_INVOKABLE bool deleteAccount(int accountId);

    Q_INVOKABLE QVariantMap sendMoney(int senderAccountId, int receiverAccountId, double amount, const QString &category, const QString &description);

    Q_INVOKABLE QVariantList getAccountTransactions(int accountId);
    Q_INVOKABLE QVariantMap getTransactionById(int transactionId);

    QSqlDatabase database() const { return m_db; }


private:
    QSqlDatabase m_db;
    QString hashPassword(const QString &password); //hashing
    bool verifyPassword(int userId, const QString& password);
};

#endif // DATABASEMANAGER_H
