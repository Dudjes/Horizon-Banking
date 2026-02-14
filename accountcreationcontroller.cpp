#include "accountcreationcontroller.h"
#include <QDateTime>
#include <QRandomGenerator>
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

AccountCreationController::AccountCreationController(DatabaseManager* dbManager, QObject *parent)
    : QObject(parent)
    , m_dbManager(dbManager)
    , m_initialDeposit(0.0)
    , m_dailyLimit(5000)
    , m_currentStep(1)
    , m_userId(-1)
{
}

void AccountCreationController::setAccountType(const QString &type)
{
    if (m_accountType != type) {
        m_accountType = type;
        emit accountTypeChanged();
    }
}

void AccountCreationController::setDailyLimit(int limit)
{
    if (m_dailyLimit != limit) {
        m_dailyLimit = limit;
        emit dailyLimitChanged();
    }
}

void AccountCreationController::setInitialDeposit(double amount)
{
    if (m_initialDeposit != amount) {
        m_initialDeposit = amount;
        emit initialDepositChanged();
    }
}

void AccountCreationController::setAccountName(const QString &name)
{
    if (m_accountName != name) {
        m_accountName = name;
        emit accountNameChanged();
    }
}

void AccountCreationController::setUserId(int userId)
{
    if (m_userId != userId) {
        m_userId = userId;
        emit userIdChanged();
        qDebug() << "AccountCreationController: User ID set to" << userId;
    }
}

bool AccountCreationController::validateStep1()
{
    if (!isValidAccountType(m_accountType)) {
        emit errorOccurred("Please select a valid account type");
        return false;
    }
    return true;
}

bool AccountCreationController::validateStep2()
{
    if (m_accountName.trimmed().isEmpty()) {
        emit errorOccurred("Please enter an account nickname");
        return false;
    }

    if (!isValidDailyLimit(m_dailyLimit)) {
        emit errorOccurred("Please enter a valid daily limit");
        return false;
    }

    if (!isValidDeposit(m_initialDeposit)) {
        emit errorOccurred("Initial deposit must be at least $0.00");
        return false;
    }

    return true;
}

bool AccountCreationController::createAccount()
{
    if (m_userId <= 0) {
        qDebug() << "Error: No user logged in. Current user ID:" << m_userId;
        emit errorOccurred("No user logged in");
        return false;
    }

    if (!validateStep1() || !validateStep2()) {
        return false;
    }

    QString accountNumber = generateIBAN();
    QString createdDate = QDateTime::currentDateTime().toString(Qt::ISODate);

    qDebug() << "=== Creating Account ===";
    qDebug() << "User ID:" << m_userId;
    qDebug() << "Account Type:" << m_accountType;
    qDebug() << "Account Name:" << m_accountName;
    qDebug() << "Initial Deposit:" << m_initialDeposit;

    // Use prepared statements for security
    QSqlQuery query(m_dbManager->database());
    query.prepare("INSERT INTO accounts (user_id, iban, account_type, accountName, balance, created_at, daily_limit) "
                  "VALUES (?, ?, ?, ?, ?, ?, ?)");
    query.addBindValue(m_userId);
    query.addBindValue(accountNumber);
    query.addBindValue(m_accountType);
    query.addBindValue(m_accountName);
    query.addBindValue(m_initialDeposit);
    query.addBindValue(createdDate);
    query.addBindValue(m_dailyLimit);

    if (!query.exec()) {
        qDebug() << "✗ Error creating account:" << query.lastError().text();
        qDebug() << "Error type:" << query.lastError().type();
        emit errorOccurred("Failed to create account. Please try again.");
        return false;
    }

    int accountId = query.lastInsertId().toInt();
    qDebug() << "✓ Account created successfully with ID:" << accountId;

    // If there's an initial deposit, record the transaction
    if (m_initialDeposit > 0) {
        QSqlQuery transactionQuery(m_dbManager->database());

        transactionQuery.prepare("INSERT INTO transactions (account_sender, account_reciever, amount, category, description, status, created_at) "
                                 "VALUES (?, ?, ?, ?, ?, ?, ?)");
        transactionQuery.addBindValue(QVariant());
        transactionQuery.addBindValue(accountId);
        transactionQuery.addBindValue(m_initialDeposit);
        transactionQuery.addBindValue("deposit");
        transactionQuery.addBindValue("Initial deposit");
        transactionQuery.addBindValue("completed");
        transactionQuery.addBindValue(createdDate);

        if (!transactionQuery.exec()) {
            qDebug() << "⚠ Warning: Failed to record initial deposit transaction:"
                     << transactionQuery.lastError().text();
        } else {
            qDebug() << "✓ Initial deposit transaction recorded";
        }
    }

    emit accountCreated(accountId);
    reset();
    return true;
}

void AccountCreationController::reset()
{
    m_accountType.clear();
    m_dailyLimit = 5000;
    m_initialDeposit = 0.0;
    m_currentStep = 1;
    m_accountName.clear();

    emit accountTypeChanged();
    emit dailyLimitChanged();
    emit initialDepositChanged();
    emit accountNameChanged();
    emit currentStepChanged();
}

void AccountCreationController::nextStep()
{
    if (m_currentStep < 3) {
        m_currentStep++;
        emit currentStepChanged();
    }
}

void AccountCreationController::previousStep()
{
    if (m_currentStep > 1) {
        m_currentStep--;
        emit currentStepChanged();
    }
}

bool AccountCreationController::isValidAccountType(const QString &type) const
{
    QStringList validTypes = {"checking", "savings", "hysavings", "creditcard"};
    return validTypes.contains(type.toLower());
}

bool AccountCreationController::isValidDailyLimit(int limit) const
{
    return limit > 0 && limit <= 100000;
}

bool AccountCreationController::isValidDeposit(double amount) const
{
    return amount >= 0.0;
}

QString AccountCreationController::generateIBAN() const
{
    // Generate a simple IBAN-like number (NL + 2 check digits + 18 digits)
    QString iban = "NL";

    // Generate 2 check digits
    iban += QString::number(QRandomGenerator::global()->bounded(10));
    iban += QString::number(QRandomGenerator::global()->bounded(10));

    // Generate 18 account digits
    for (int i = 0; i < 18; i++) {
        iban += QString::number(QRandomGenerator::global()->bounded(10));
    }

    return iban;
}
