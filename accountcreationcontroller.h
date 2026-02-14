#ifndef ACCOUNTCREATIONCONTROLLER_H
#define ACCOUNTCREATIONCONTROLLER_H

#include <QObject>
#include <QString>
#include "DatabaseManager.h"

class AccountCreationController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString accountType READ accountType WRITE setAccountType NOTIFY accountTypeChanged)
    Q_PROPERTY(int dailyLimit READ dailyLimit WRITE setDailyLimit NOTIFY dailyLimitChanged)
    Q_PROPERTY(double initialDeposit READ initialDeposit WRITE setInitialDeposit NOTIFY initialDepositChanged)
    Q_PROPERTY(QString accountName READ accountName WRITE setAccountName NOTIFY accountNameChanged)
    Q_PROPERTY(int currentStep READ currentStep NOTIFY currentStepChanged)
    Q_PROPERTY(int userId READ userId NOTIFY userIdChanged)

public:
    explicit AccountCreationController(DatabaseManager* dbManager, QObject *parent = nullptr);

    // Property getters
    QString accountType() const { return m_accountType; }
    int dailyLimit() const { return m_dailyLimit; }
    double initialDeposit() const { return m_initialDeposit; }
    QString accountName() const { return m_accountName; }
    int currentStep() const { return m_currentStep; }
    int userId() const { return m_userId; }

    // Property setters
    void setAccountType(const QString &type);
    void setDailyLimit(int limit);
    void setInitialDeposit(double amount);
    void setAccountName(const QString &name);

    //Invokable methods for QML
    Q_INVOKABLE bool validateStep1();
    Q_INVOKABLE bool validateStep2();
    Q_INVOKABLE bool createAccount();
    Q_INVOKABLE void reset();
    Q_INVOKABLE void nextStep();
    Q_INVOKABLE void previousStep();
    Q_INVOKABLE void setUserId(int userId);

signals:
    void accountTypeChanged();
    void dailyLimitChanged();
    void initialDepositChanged();
    void accountNameChanged();
    void currentStepChanged();
    void accountCreated(int accountId);
    void errorOccurred(const QString &error);
    void userIdChanged();

private:
    DatabaseManager* m_dbManager;
    QString m_accountType;
    int m_dailyLimit;
    double m_initialDeposit;
    QString m_accountName;
    int m_currentStep;
    int m_userId;

    bool isValidAccountType(const QString &type) const;
    bool isValidDailyLimit(int limit) const;
    bool isValidDeposit(double amount) const;
    QString generateIBAN() const;
};

#endif
