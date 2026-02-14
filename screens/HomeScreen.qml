import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "qrc:/components"

Rectangle {
    id: root
    anchors.fill: parent
    color: "#F7F9FC"

    property int userId: -1
    property var userInfo: ({})
    signal logoutRequested()
    signal goToAccountStep1()

    ListModel { id: accountsModel }

    //Update user info & accounts when userId changes
    onUserIdChanged: {
        if (userId !== -1) {
            loadUserInfo()
            loadAccounts()
        } else {
            userInfo = {}
            accountsModel.clear()
        }
    }

    //Reload accounts when screen becomes visible again
    StackView.onActivated: {
        console.log("MainHomeScreen activated, reloading accounts...")
        loadAccounts()
        loadUserInfo()
    }

    function loadUserInfo() {
        if (userId === -1) return
        var info = dbManager.getUser(userId)
        userInfo = info ? info : {}
    }

    function loadAccounts() {
        accountsModel.clear()
        if (userId === -1) return
        var accounts = dbManager.getUserAccounts(userId)
        for (var i = 0; i < accounts.length; i++) {
            accountsModel.append(accounts[i])
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        //Header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 95
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#293173" }
                GradientStop { position: 1.0; color: "#2C76FF" }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16

                Rectangle {
                    width: 40; height: 40; radius: 8; color: "#4DA3FF"
                    Text { anchors.centerIn: parent; text: "HB"; color: "white"; font.pixelSize: 18; font.bold: true }
                }

                ColumnLayout { Layout.fillWidth: true
                    Text { text: "SecureBank"; font.pixelSize: 18; font.bold: true; color: "white" }
                    Text { text: userInfo.firstname ? "Welcome back, " + userInfo.firstname : "Welcome back"; font.pixelSize: 12; color: "#DDE6FF" }
                }

                ComboBox {
                    id: userMenu
                    width: 130
                    height: 60
                    model: ["Settings", "Logout"]
                    currentIndex: -1  // Start with no selection
                    displayText: ""   // Don't show any text by default

                    background: Rectangle {
                        color: "#2F6DAE"
                        radius: 8
                        anchors.fill: parent
                        //hover effect
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: parent.color = "#3A7BC1"
                            onExited: parent.color = "#2F6DAE"
                        }
                    }
                    contentItem: Row {
                        spacing: 6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        Rectangle {
                            width: 30
                            height: 30
                            radius: 6
                            color: "#57AEE0"
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: "HB"
                                color: "white"
                                font.pixelSize: 13
                                font.bold: true
                            }
                        }
                        Text {
                            text: userMenu.currentIndex >= 0 ? userMenu.displayText : "Menu"
                            anchors.verticalCenter: parent.verticalCenter
                            color: "white"
                            font.pixelSize: 14
                        }
                    }
                    onActivated: function(i) {
                        if (i === 0) {
                            // Navigate to Settings
                            stack.push(userSettings, {
                                userId: root.userId
                            })
                            userMenu.currentIndex = -1
                        } else if (i === 1) {
                            logoutRequested()
                            userMenu.currentIndex = -1
                        }
                    }
                }
            }
        }

        //Body
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Column {
                width: parent.parent.width
                spacing: 20
                topPadding: 20
                bottomPadding: 20


                //Total Balance
                Rectangle {
                    width: 325
                    height: 160
                    radius: 20
                    anchors.horizontalCenter: parent.horizontalCenter
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#B4E3FF" }
                        GradientStop { position: 0.3; color: "#57AEE0" }
                        GradientStop { position: 0.75; color: "#3592DA" }
                        GradientStop { position: 1.0; color: "#106FC7" }
                    }
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Text {
                                text: "Total balance"
                                font.pointSize: 20
                                color: "white"
                                opacity: 0.9
                            }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                width: 120
                                height: 40
                                radius: 20
                                color: "white"
                                opacity: 0.95

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: "+"
                                        font.pointSize: 20
                                        font.bold: true
                                        color: "#106FC7"
                                    }

                                    Text {
                                        text: "New Account"
                                        font.pointSize: 13
                                        font.bold: true
                                        color: "#106FC7"
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    hoverEnabled: true

                                    onEntered: parent.opacity = 1.0
                                    onExited: parent.opacity = 0.95
                                    onClicked: goToAccountStep1()
                                }
                            }
                        }
                        Text {
                            text: "$" + getTotalBalance()
                            font.pointSize: 32
                            font.bold: true
                            color: "white"
                            horizontalAlignment: Text.AlignLeft
                        }
                        Text {
                            text: "↑ 2.4%"
                            font.pointSize: 12
                            color: "#A5D6A7"
                            horizontalAlignment: Text.AlignLeft
                        }
                    }
                }

                //Payment Accounts
                Column {
                    width: parent.width
                    spacing: 15
                    anchors.horizontalCenter: parent.horizontalCenter

                    Text {
                        text: "Payment Accounts"
                        font.pointSize: 18
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        width: parent.width
                    }

                    Rectangle {
                        width: parent.width - 40
                        height: 2
                        color: "#E0E0E0"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Column {
                        width: parent.width
                        spacing: 10
                        anchors.horizontalCenter: parent.horizontalCenter

                        Repeater {
                            model: accountsModel
                            delegate: MainAccount {
                                accountName: model.name
                                accountIban: model.iban
                                accountType: model.type
                                accountBalance: Number(model.balance)
                                anchors.horizontalCenter: parent.horizontalCenter

                                onAccountClicked: {
                                    stack.push(accountDetail, {
                                        userId: root.userId,
                                        accountId: model.id,
                                        accountName: accountName,
                                        accountIban: accountIban,
                                        accountType: accountType,
                                        accountBalance: accountBalance
                                    })
                                }
                            }
                        }
                    }

                    //Empty state
                    Item {
                        width: parent.width
                        height: 200
                        visible: accountsModel.count === 0

                        Column {
                            anchors.centerIn: parent
                            spacing: 15

                            Text {
                                text: "No accounts yet"
                                font.pixelSize: 18
                                color: "#666666"
                                horizontalAlignment: Text.AlignHCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            Text {
                                text: "Tap the + button to create your first account"
                                font.pixelSize: 14
                                color: "#999999"
                                horizontalAlignment: Text.AlignHCenter
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }
                    }
                }
            }
        }
    }

    //Calculate total balance
    function getTotalBalance() {
        var total = 0
        for (var i = 0; i < accountsModel.count; i++) {
            total += parseFloat(accountsModel.get(i).balance || 0)
        }
        return total.toFixed(2)
    }
}
