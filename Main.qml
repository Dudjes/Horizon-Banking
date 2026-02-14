import QtQuick 2.15
import QtQuick.Controls 2.15
import "screens"
import "screens/AccountCreation"

ApplicationWindow {
    id: appWindow
    width: 360
    height: 640
    visible: true

    property int currentUserId: -1

    StackView {
        id: stack
        anchors.fill: parent
        initialItem: homeScreen
    }


    Component {
        id: homeScreen
        Home {
            onGoToLoginRequested: stack.push(loginScreen)
            onGoToRegisterRequested: stack.push(registerScreen)
            onGoToHomeScreen: {
                appWindow.currentUserId = 2  // Example user
                accountController.setUserId(appWindow.currentUserId)
                stack.push(userHomeScreen, { userId: appWindow.currentUserId })
            }
        }
    }


    // LOGIN SCREEN
    Component {
        id: loginScreen
        LoginScreen {
            onLoginSuccessful: function(userId) {
                appWindow.currentUserId = userId
                accountController.setUserId(userId)
                stack.replace(userHomeScreen, { userId: userId })
            }
            onGoToRegisterRequested: stack.push(registerScreen)
            onGoToHomeRequested: stack.push(homeScreen)
        }
    }



    Component {
        id: registerScreen
        RegisterScreen {
            onGoToHomeRequested: stack.push(homeScreen)
            onGoToLoginRequested: stack.push(loginScreen)
        }
    }


    Component {
        id: userHomeScreen
        HomeScreen {
            onLogoutRequested: {
                appWindow.currentUserId = -1
                accountController.setUserId(-1)
                stack.replace(homeScreen)
            }

            onGoToAccountStep1: stack.push(accountStep1, { userId: appWindow.currentUserId })
        }
    }



    Component {
        id: accountStep1
        AccountCreationS1 {
            onGoToAccountStep2: stack.push(accountStep2, { userId: appWindow.currentUserId })
            onGoToHomeScreen: stack.push(userHomeScreen, { userId: appWindow.currentUserId })
        }
    }


    Component {
        id: accountStep2
        AccountCreationS2 {
            onGoToAccountStep3: stack.push(accountStep3, { userId: appWindow.currentUserId })
            onGoToAccountStep1: stack.push(accountStep1, { userId: appWindow.currentUserId })
        }
    }


    Component {
        id: accountStep3
        AccountCreationS3 {
            onGoToAccountStep2: stack.push(accountStep2, { userId: appWindow.currentUserId })
            onGoToHomeScreen: stack.push(userHomeScreen, { userId: appWindow.currentUserId })
        }
    }

    Component {
        id: accountDetail
        AccountDetailScreen {
            onGoToHomeScreen: stack.push(userHomeScreen, { userId: appWindow.currentUserId })
            onGoToTransactionDetail: function(txId) {
                stack.push(transactionDetail, {
                    transactionId: txId,
                    currentAccountId: accountId
                })
            }
        }
    }

    Component {
        id: transactionDetail
        TransactionDetailScreen {
            onGoBack: stack.pop()
        }
    }

    Component {
        id: userSettings
        UserSettings {
            onGoBack: stack.pop()
            onGoToHomeRequested: stack.push(homeScreen)
        }
    }

    Component {
        id: accountSettings
        AccountSettings {
            onGoBack: stack.pop()
            onGoToHomeScreen: function(userId) {
                appWindow.currentUserId = userId
                accountController.setUserId(userId)
                stack.replace(userHomeScreen, { userId: userId })
            }
        }
    }
}
