#include "DatabaseManager.h"
#include <QDebug>
#include <QSqlQuery>
#include <QSqlError>
#include <QCryptographicHash>
#include <QFileInfo>
#include <QFile>
#include <QStandardPaths>
#include <QDir>


DatabaseManager::DatabaseManager(QObject *parent)
    : QObject(parent)
{
    qDebug() << "=== DatabaseManager Constructor Called ===";

    // Get writable location on Android
    QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(dataPath);

    QString dbPath = dataPath + "/Horizon-banking-database.db";

    qDebug() << "Target database path:" << dbPath;

    // Check if database already exists
    QFileInfo dbFileInfo(dbPath);
    if (!dbFileInfo.exists()) {
        qDebug() << "Database doesn't exist, copying from resources...";

        // Copy from resources to writable location
        QString resourcePath = ":/Horizon-banking-database.db";

        if (QFile::exists(resourcePath)) {
            if (QFile::copy(resourcePath, dbPath)) {
                qDebug() << "✓ Database copied successfully from resources";
                // Make it writable
                QFile::setPermissions(dbPath, QFile::WriteOwner | QFile::ReadOwner);
            } else {
                qDebug() << "✗ Failed to copy database from resources";
                qDebug() << "Error:" << QFile(resourcePath).errorString();
            }
        } else {
            qDebug() << "✗ Database not found in resources at:" << resourcePath;
        }
    } else {
        qDebug() << "Database already exists at target location";
    }

    // Now open the database
    if (openDatabase(dbPath)) {
        qDebug() << "✓ Database opened successfully";
    } else {
        qDebug() << "✗ Failed to open database";
    }

    qDebug() << "=== Constructor Complete ===";
}

bool DatabaseManager::openDatabase(const QString &dbPath)
{
    qDebug() << "--- openDatabase called with path:" << dbPath;

    QFileInfo checkFile(dbPath);
    if (!checkFile.exists()) {
        qDebug() << "ERROR: Database file does not exist at:" << dbPath;
        return false;
    }

    if (m_db.isValid() && m_db.isOpen()) {
        qDebug() << "Database already open";
        return true;
    }

    // Remove existing connection if any
    if (QSqlDatabase::contains("qt_sql_default_connection")) {
        qDebug() << "Removing existing connection";
        QSqlDatabase::removeDatabase("qt_sql_default_connection");
    }

    m_db = QSqlDatabase::addDatabase("QSQLITE");
    m_db.setDatabaseName(dbPath);

    qDebug() << "Attempting to open database...";
    if (!m_db.open()) {
        qDebug() << "ERROR opening database:" << m_db.lastError().text();
        return false;
    }

    qDebug() << "✓ Database opened successfully";
    qDebug() << "Database valid:" << m_db.isValid();
    qDebug() << "Database open:" << m_db.isOpen();
    return true;
}

void DatabaseManager::closeDatabase()
{
    if (m_db.isOpen()) {
        m_db.close();
        qDebug() << "Database closed";
    }
}

QString DatabaseManager::hashPassword(const QString &password){
    QByteArray hash = QCryptographicHash::hash(
        password.toUtf8(),
        QCryptographicHash::Sha256
        );
    return QString(hash.toHex());
}

bool DatabaseManager::createUser(const QString &firstName, const QString &lastName, const QString &email, const QString &password, const QString &role)
{
    if (!m_db.isOpen()) {
        qDebug() << "DB not open in createUser";
        return false;
    }

    QSqlQuery query(m_db);

    QString hashedPassword = hashPassword(password); //password hashing

    query.prepare("INSERT INTO users (firstname, lastname, email, password, role) "
                  "VALUES (:firstname, :lastname, :email, :password, :role)");

    query.bindValue(":firstname", firstName);
    query.bindValue(":lastname", lastName);
    query.bindValue(":email", email);
    query.bindValue(":password", hashedPassword);
    query.bindValue(":role", role);

    if (!query.exec()) {
        qDebug() << "Error creating user:" << query.lastError().text();
        return false;
    }

    qDebug() << "User created successfully:" << email;
    return true;
}

int DatabaseManager::loginUser(const QString &email, const QString &password)
{
    if (!m_db.isOpen()) {
        qDebug() << "DB not open in loginUser";
        return -1;  // Return -1 for error
    }

    QSqlQuery query(m_db);

    QString hashedPassword = hashPassword(password);

    // Changed 'id' to 'user_id'
    query.prepare("SELECT user_id FROM users WHERE email = :email AND password = :password");
    query.bindValue(":email", email);
    query.bindValue(":password", hashedPassword);

    if (!query.exec()) {
        qDebug() << "Error in loginUser:" << query.lastError().text();
        return -1;
    }

    if (query.next()) {
        int userId = query.value(0).toInt();
        qDebug() << "✓ Login successful! User ID:" << userId;
        return userId;  // Return user ID on success
    } else {
        qDebug() << "✗ Login failed - Invalid email or password";
        return 0;  // Return 0 for invalid credentials
    }
}

QVariantMap DatabaseManager::getUser(int userId)
{
    QVariantMap user;

    QSqlQuery query;
    query.prepare("SELECT user_id, firstname, lastname, email, role FROM users WHERE user_id = ?");
    query.addBindValue(userId);

    if (!query.exec()) {
        qWarning() << "Failed to query user:" << query.lastError().text();
        return user;
    }

    if (query.next()) {
        user["id"] = query.value("user_id").toInt();
        user["firstname"] = query.value("firstname").toString();
        user["lastname"] = query.value("lastname").toString();
        user["email"] = query.value("email").toString();
        user["role"] = query.value("role").toString();
    }

    return user;
}


bool DatabaseManager::testConnection(){
    bool isOpen = m_db.isOpen();
    qDebug() << "Database connection test - isOpen:" << isOpen;

    if (isOpen) {
        QSqlQuery query(m_db);
        if (query.exec("SELECT 1")) {
            qDebug() << "Database query test: SUCCESS";
            return true;
        } else {
            qDebug() << "Database query test FAILED:" << query.lastError().text();
        }
    }

    return false;
}

QVariantList DatabaseManager::getUserAccounts(int userId){
    QVariantList accounts;

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in getUserAccounts";
        return accounts;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT account_id, accountName, account_type, balance, iban, daily_limit, created_at "
                  "FROM accounts WHERE user_id = ? ORDER BY created_at DESC");
    query.addBindValue(userId);

    if (!query.exec()) {
        qDebug() << "Error fetching accounts:" << query.lastError().text();
        return accounts;
    }

    while (query.next()) {
        QVariantMap account;
        account["id"] = query.value("account_id").toInt();
        account["name"] = query.value("accountName").toString();
        account["type"] = query.value("account_type").toString();
        account["balance"] = query.value("balance").toDouble();
        account["iban"] = query.value("iban").toString();
        account["dailyLimit"] = query.value("daily_limit").toInt();
        account["createdAt"] = query.value("created_at").toString();

        accounts.append(account);
    }

    qDebug() << "Found" << accounts.count() << "accounts for user" << userId;
    return accounts;
}

QVariantList DatabaseManager::getUserAccountsByType(int userId, const QString &accountType){
    QVariantList accounts;

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in getUserAccountsByType";
        return accounts;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT account_id, accountName, account_type, balance, iban, daily_limit, created_at "
                  "FROM accounts WHERE user_id = ? AND account_type = ? ORDER BY created_at DESC");
    query.addBindValue(userId);
    query.addBindValue(accountType);

    if (!query.exec()) {
        qDebug() << "Error fetching accounts by type:" << query.lastError().text();
        return accounts;
    }

    while (query.next()) {
        QVariantMap account;
        account["id"] = query.value("account_id").toInt();
        account["name"] = query.value("accountName").toString();
        account["type"] = query.value("account_type").toString();
        account["balance"] = query.value("balance").toDouble();
        account["iban"] = query.value("iban").toString();
        account["dailyLimit"] = query.value("daily_limit").toInt();
        account["createdAt"] = query.value("created_at").toString();

        accounts.append(account);
    }

    qDebug() << "Found" << accounts.count() << accountType << "accounts for user" << userId;
    return accounts;
}

QVariantMap DatabaseManager::sendMoney(int senderAccountId, int receiverAccountId, double amount, const QString &category, const QString &description){
    QVariantMap result;
    result["success"] = false;
    result["message"] = "";
    result["transactionId"] = -1;

    if (!m_db.isOpen()) {
        result["message"] = "Database not open";
        return result;
    }

    // Validation
    if (amount <= 0) {
        result["message"] = "Amount must be greater than zero";
        return result;
    }
    if (senderAccountId == receiverAccountId) {
        result["message"] = "Cannot transfer to the same account";
        return result;
    }

    // Start transaction
    if (!m_db.transaction()) {
        result["message"] = "Failed to start transaction";
        return result;
    }

    QSqlQuery query(m_db);

    // Check sender balance
    query.prepare("SELECT balance FROM accounts WHERE account_id = ?");
    query.addBindValue(senderAccountId);
    if (!query.exec() || !query.next()) {
        m_db.rollback();
        result["message"] = "Sender account not found";
        return result;
    }

    double senderBalance = query.value(0).toDouble();
    if (senderBalance < amount) {
        m_db.rollback();
        result["message"] = "Insufficient balance";
        return result;
    }

    // Check receiver exists
    query.prepare("SELECT account_id FROM accounts WHERE account_id = ?");
    query.addBindValue(receiverAccountId);
    if (!query.exec() || !query.next()) {
        m_db.rollback();
        result["message"] = "Receiver account not found";
        return result;
    }

    // Deduct from sender
    query.prepare("UPDATE accounts SET balance = balance - ? WHERE account_id = ?");
    query.addBindValue(amount);
    query.addBindValue(senderAccountId);
    if (!query.exec()) {
        m_db.rollback();
        result["message"] = "Failed to deduct from sender: " + query.lastError().text();
        return result;
    }

    // Add to receiver
    query.prepare("UPDATE accounts SET balance = balance + ? WHERE account_id = ?");
    query.addBindValue(amount);
    query.addBindValue(receiverAccountId);
    if (!query.exec()) {
        m_db.rollback();
        result["message"] = "Failed to add to receiver: " + query.lastError().text();
        return result;
    }

    // Record transaction - FIXED COLUMN NAMES
    QSqlQuery insertQuery(m_db);
    insertQuery.prepare("INSERT INTO transactions (account_sender, account_reciever, amount, category, description, status, created_at) "
                        "VALUES (?, ?, ?, ?, ?, ?, ?)");
    insertQuery.addBindValue(senderAccountId);
    insertQuery.addBindValue(receiverAccountId);
    insertQuery.addBindValue(amount);
    insertQuery.addBindValue(category);
    insertQuery.addBindValue(description);
    insertQuery.addBindValue("completed");
    insertQuery.addBindValue(QDateTime::currentDateTime().toString(Qt::ISODate));

    qDebug() << "Attempting INSERT with values:" << senderAccountId << receiverAccountId << amount << category << description;

    if (!insertQuery.exec()) {
        m_db.rollback();
        qDebug() << "SQL Error:" << insertQuery.lastError().text();
        result["message"] = "Failed to record transaction: " + insertQuery.lastError().text();
        return result;
    }

    int transactionId = insertQuery.lastInsertId().toInt();

    // Commit transaction
    if (!m_db.commit()) {
        m_db.rollback();
        result["message"] = "Failed to commit transaction";
        return result;
    }

    // Success!
    result["success"] = true;
    result["message"] = "Transfer successful";
    result["transactionId"] = transactionId;

    qDebug() << "Transfer successful: $" << amount
             << "from account" << senderAccountId
             << "to account" << receiverAccountId;

    return result;
}

QVariantList DatabaseManager::getAccountTransactions(int accountId){
    QVariantList transactions;

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in getAccountTransactions";
        return transactions;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT transaction_id, account_sender, account_reciever, amount, category, description, status, created_at "
                  "FROM transactions WHERE account_sender = ? OR account_reciever = ? ORDER BY created_at DESC");
    query.addBindValue(accountId);
    query.addBindValue(accountId);

    if (!query.exec()) {
        qDebug() << "Error fetching transactions:" << query.lastError().text();
        return transactions;
    }

    while (query.next()) {
        QVariantMap transaction;
        transaction["id"] = query.value("transaction_id").toInt();
        transaction["sender"] = query.value("account_sender").toInt();
        transaction["receiver"] = query.value("account_reciever").toInt();
        transaction["amount"] = query.value("amount").toDouble();
        transaction["category"] = query.value("category").toString();
        transaction["description"] = query.value("description").toString();
        transaction["status"] = query.value("status").toString();
        transaction["created_at"] = query.value("created_at").toString();

        transactions.append(transaction);
    }

    qDebug() << "Found " << transactions.count() << " transaction for account " << accountId;
    return transactions;
}

QVariantMap DatabaseManager::getAccountById(int accountId) {
    QVariantMap account;
    if (!m_db.isOpen()) {
        qDebug() << "Database not open in getAccountById";
        return account;
    }

    QSqlQuery query;
    QString queryString = QString("SELECT account_id, user_id, accountName, iban, account_type, balance, daily_limit "
                                  "FROM accounts WHERE account_id = %1").arg(accountId);

    qDebug() << "Executing query:" << queryString;

    if (!query.exec(queryString)) {
        qDebug() << "Error in getAccountById:" << query.lastError().text();
        return account;
    }

    if (query.next()) {
        account["id"] = query.value("account_id").toInt();
        account["userId"] = query.value("user_id").toInt();
        account["name"] = query.value("accountName").toString();
        account["iban"] = query.value("iban").toString();
        account["type"] = query.value("account_type").toString();
        account["balance"] = query.value("balance").toDouble();
        account["dailyLimit"] = query.value("daily_limit").toDouble();
        qDebug() << "Found account:" << account["name"] << account["iban"];
    } else {
        qDebug() << "No account found with ID:" << accountId;
    }
    return account;
}

QVariantMap DatabaseManager::getTransactionById(int transactionId) {
    QVariantMap transaction;

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in getTransactionById";
        return transaction;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT transaction_id, account_sender, account_reciever, amount, "
                  "category, description, status, created_at "
                  "FROM transactions WHERE transaction_id = ?");
    query.addBindValue(transactionId);

    if (!query.exec()) {
        qDebug() << "Error in getTransactionById:" << query.lastError().text();
        return transaction;
    }

    if (query.next()) {
        transaction["id"] = query.value("transaction_id").toInt();
        transaction["sender"] = query.value("account_sender").toInt();
        transaction["receiver"] = query.value("account_reciever").toInt();
        transaction["amount"] = query.value("amount").toDouble();
        transaction["category"] = query.value("category").toString();
        transaction["description"] = query.value("description").toString();
        transaction["status"] = query.value("status").toString();
        transaction["created_at"] = query.value("created_at").toString();

        qDebug() << "Found transaction:" << transaction["id"] << "Sender:" << transaction["sender"] << "Receiver:" << transaction["receiver"];
    } else {
        qDebug() << "No transaction found with ID:" << transactionId;
    }

    return transaction;
}

bool DatabaseManager::updateUser(int userId,
                                 const QString& firstname,
                                 const QString& lastname,
                                 const QString& email,
                                 const QString& oldPassword,
                                 const QString& newPassword) {
    // Validate input
    if (userId <= 0) {
        qWarning() << "Invalid user ID";
        return false;
    }

    if (firstname.trimmed().isEmpty() || lastname.trimmed().isEmpty() || email.trimmed().isEmpty()) {
        qWarning() << "First name, last name, and email cannot be empty";
        return false;
    }

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in updateUser";
        return false;
    }

    // Check if we need to update password
    bool updatePassword = !oldPassword.isEmpty() && !newPassword.isEmpty();

    if (updatePassword) {
        // Verify old password
        if (!verifyPassword(userId, oldPassword)) {
            qWarning() << "Old password is incorrect";
            return false;
        }

        if (newPassword.length() < 6) {
            qWarning() << "New password must be at least 6 characters";
            return false;
        }
    }

    QSqlQuery query(m_db);

    if (updatePassword) {
        // Update user info including password
        QString hashedPassword = hashPassword(newPassword);

        query.prepare("UPDATE users SET firstname = :firstname, lastname = :lastname, "
                      "email = :email, password = :password WHERE user_id = :userId");
        query.bindValue(":firstname", firstname.trimmed());
        query.bindValue(":lastname", lastname.trimmed());
        query.bindValue(":email", email.trimmed());
        query.bindValue(":password", hashedPassword);
        query.bindValue(":userId", userId);
    } else {
        // Update user info without password
        query.prepare("UPDATE users SET firstname = :firstname, lastname = :lastname, "
                      "email = :email WHERE user_id = :userId");
        query.bindValue(":firstname", firstname.trimmed());
        query.bindValue(":lastname", lastname.trimmed());
        query.bindValue(":email", email.trimmed());
        query.bindValue(":userId", userId);
    }

    if (!query.exec()) {
        qWarning() << "Failed to update user:" << query.lastError().text();
        return false;
    }

    if (query.numRowsAffected() == 0) {
        qWarning() << "No user found with ID:" << userId;
        return false;
    }

    qDebug() << "✓ User updated successfully. ID:" << userId;
    return true;
}

bool DatabaseManager::deleteUser(int userId) {
    if (userId <= 0) {
        qWarning() << "Invalid user ID";
        return false;
    }

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in deleteUser";
        return false;
    }

    // Start transaction to ensure all deletes succeed or none do
    if (!m_db.transaction()) {
        qWarning() << "Failed to start transaction:" << m_db.lastError().text();
        return false;
    }

    QSqlQuery query(m_db);

    // First, get all account IDs for this user
    query.prepare("SELECT account_id FROM accounts WHERE user_id = :userId");
    query.bindValue(":userId", userId);

    if (!query.exec()) {
        qWarning() << "Failed to get user accounts:" << query.lastError().text();
        m_db.rollback();
        return false;
    }

    QList<int> accountIds;
    while (query.next()) {
        accountIds.append(query.value(0).toInt());
    }

    // Delete all transactions for these accounts
    for (int accountId : accountIds) {
        QSqlQuery deleteTransactions(m_db);
        deleteTransactions.prepare("DELETE FROM transactions WHERE account_sender = :accountId OR account_reciever = :accountId");
        deleteTransactions.bindValue(":accountId", accountId);

        if (!deleteTransactions.exec()) {
            qWarning() << "Failed to delete transactions for account:" << accountId << deleteTransactions.lastError().text();
            m_db.rollback();
            return false;
        }
    }

    // Delete all accounts for this user
    QSqlQuery deleteAccounts(m_db);
    deleteAccounts.prepare("DELETE FROM accounts WHERE user_id = :userId");
    deleteAccounts.bindValue(":userId", userId);

    if (!deleteAccounts.exec()) {
        qWarning() << "Failed to delete user accounts:" << deleteAccounts.lastError().text();
        m_db.rollback();
        return false;
    }

    // Finally, delete the user
    QSqlQuery deleteUser(m_db);
    deleteUser.prepare("DELETE FROM users WHERE user_id = :userId");
    deleteUser.bindValue(":userId", userId);

    if (!deleteUser.exec()) {
        qWarning() << "Failed to delete user:" << deleteUser.lastError().text();
        m_db.rollback();
        return false;
    }

    if (deleteUser.numRowsAffected() == 0) {
        qWarning() << "No user found with ID:" << userId;
        m_db.rollback();
        return false;
    }

    // Commit transaction
    if (!m_db.commit()) {
        qWarning() << "Failed to commit transaction:" << m_db.lastError().text();
        m_db.rollback();
        return false;
    }

    qDebug() << "✓ User deleted successfully. ID:" << userId;
    qDebug() << "Deleted" << accountIds.size() << "accounts and their transactions";

    return true;
}

bool DatabaseManager::verifyPassword(int userId, const QString& password) {
    if (!m_db.isOpen()) {
        qDebug() << "Database not open in verifyPassword";
        return false;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT password FROM users WHERE user_id = :userId");
    query.bindValue(":userId", userId);

    if (!query.exec() || !query.next()) {
        qWarning() << "Failed to get user password:" << query.lastError().text();
        return false;
    }

    QString storedHash = query.value(0).toString();
    QString inputHash = hashPassword(password);

    return storedHash == inputHash;
}

bool DatabaseManager::updateAccount(int accountId,
                                    const QString& accountName,
                                    double dailyLimit) {
    if (accountId <= 0) {
        qWarning() << "Invalid account ID";
        return false;
    }

    if (accountName.trimmed().isEmpty()) {
        qWarning() << "Account name cannot be empty";
        return false;
    }

    if (dailyLimit < 0) {
        qWarning() << "Daily limit cannot be negative";
        return false;
    }

    if (dailyLimit > 100000) {
        qWarning() << "Daily limit cannot exceed $100,000";
        return false;
    }

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in updateAccount";
        return false;
    }

    QSqlQuery query(m_db);
    query.prepare("UPDATE accounts SET accountName = :accountName, daily_limit = :dailyLimit "
                  "WHERE account_id = :accountId");
    query.bindValue(":accountName", accountName.trimmed());
    query.bindValue(":dailyLimit", dailyLimit);
    query.bindValue(":accountId", accountId);

    if (!query.exec()) {
        qWarning() << "Failed to update account:" << query.lastError().text();
        return false;
    }

    if (query.numRowsAffected() == 0) {
        qWarning() << "No account found with ID:" << accountId;
        return false;
    }

    qDebug() << "✓ Account updated successfully. ID:" << accountId;
    return true;
}

bool DatabaseManager::deleteAccount(int accountId) {
    if (accountId <= 0) {
        qWarning() << "Invalid account ID";
        return false;
    }

    if (!m_db.isOpen()) {
        qDebug() << "Database not open in deleteAccount";
        return false;
    }

    // Start transaction to ensure all deletes succeed or none do
    if (!m_db.transaction()) {
        qWarning() << "Failed to start transaction:" << m_db.lastError().text();
        return false;
    }

    // Delete all transactions for this account
    QSqlQuery deleteTransactions(m_db);
    deleteTransactions.prepare("DELETE FROM transactions WHERE account_sender = :accountId OR account_reciever = :accountId");
    deleteTransactions.bindValue(":accountId", accountId);

    if (!deleteTransactions.exec()) {
        qWarning() << "Failed to delete transactions:" << deleteTransactions.lastError().text();
        m_db.rollback();
        return false;
    }

    int transactionsDeleted = deleteTransactions.numRowsAffected();

    // Delete the account
    QSqlQuery deleteAccount(m_db);
    deleteAccount.prepare("DELETE FROM accounts WHERE account_id = :accountId");
    deleteAccount.bindValue(":accountId", accountId);

    if (!deleteAccount.exec()) {
        qWarning() << "Failed to delete account:" << deleteAccount.lastError().text();
        m_db.rollback();
        return false;
    }

    if (deleteAccount.numRowsAffected() == 0) {
        qWarning() << "No account found with ID:" << accountId;
        m_db.rollback();
        return false;
    }

    // Commit transaction
    if (!m_db.commit()) {
        qWarning() << "Failed to commit transaction:" << m_db.lastError().text();
        m_db.rollback();
        return false;
    }

    qDebug() << "✓ Account deleted successfully. ID:" << accountId;
    qDebug() << "Deleted" << transactionsDeleted << "transactions";

    return true;
}
