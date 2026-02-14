import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#f5f5f5"

    signal goToHomeScreen()
    signal goToAccountStep2()

    property int userId: -1

    //account properties based on accountType
    property var accountInfo: {
        var type = accountController.accountType

        if (type === "savings") {
            return {
                title: "Savings Account",
                color: "#00c853",
                lightColor: "#00e676",
                displayName: "Savings Account",
                interestRate: "2.5%"
            }
        } else if (type === "checking") {
            return {
                title: "Checking Account",
                color: "#2196F3",
                lightColor: "#64B5F6",
                displayName: "Checking Account",
                interestRate: "0.1%"
            }
        } else if (type === "hysavings") {
            return {
                title: "High-Yield Savings Account",
                color: "#FFD700",
                lightColor: "#FFE55C",
                displayName: "High-Yield Savings",
                interestRate: "4.2%"
            }
        } else if (type === "creditcard") {
            return {
                title: "Credit Card",
                color: "#9C27B0",
                lightColor: "#BA68C8",
                displayName: "Credit Card",
                interestRate: "Variable APR"
            }
        }

        //default
        return {
            title: "Account",
            color: "#757575",
            lightColor: "#BDBDBD",
            displayName: "Account",
            interestRate: "N/A"
        }
    }

    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: parent.width
            spacing: 0

            //header
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 80
                color: "#3d5afe"

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: parent.radius
                    color: parent.color
                }

                Text {
                    anchors.centerIn: parent
                    text: "Confirm New Account"
                    color: "white"
                    font.pixelSize: 20
                    font.bold: true
                }
            }

            //Success card
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 180
                Layout.margins: 20
                Layout.topMargin: 20
                color: root.accountInfo.color
                radius: 12

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 15

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 60
                        height: 60
                        color: root.accountInfo.lightColor
                        radius: 30
                        opacity: 0.4

                        Text {
                            anchors.centerIn: parent
                            text: "✓"
                            color: "white"
                            font.pixelSize: 32
                            font.bold: true
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "You're Almost Done!"
                        color: "white"
                        font.pixelSize: 24
                        font.bold: true
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Review your account details before confirming"
                        color: "white"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }

            //account details
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: detailsColumn.implicitHeight
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                color: "white"
                radius: 12

                ColumnLayout {
                    id: detailsColumn
                    width: parent.width
                    spacing: 0

                    //account type
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20

                        Text {
                            text: "Account Type"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.fillWidth: true
                        }

                        Text {
                            text: root.accountInfo.displayName
                            font.pixelSize: 14
                            color: "#2c3e50"
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        height: 1
                        color: "#e0e0e0"
                    }

                    //account name
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20

                        Text {
                            text: "Account Name"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.fillWidth: true
                        }

                        Text {
                            text: accountController.accountName
                            font.pixelSize: 14
                            color: "#2c3e50"
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        height: 1
                        color: "#e0e0e0"
                    }

                    //daily limit
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20

                        Text {
                            text: "Daily limit"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "$" + accountController.dailyLimit
                            font.pixelSize: 14
                            color: "#2c3e50"
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        height: 1
                        color: "#e0e0e0"
                    }

                    //initial deposit
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20

                        Text {
                            text: "Initial deposit"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "$" + accountController.initialDeposit.toFixed(2)
                            font.pixelSize: 14
                            color: "#2c3e50"
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        height: 1
                        color: "#e0e0e0"
                    }

                    //interest rate
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20

                        Text {
                            text: "Interest Rate"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.fillWidth: true
                        }

                        Text {
                            text: root.accountInfo.interestRate
                            font.pixelSize: 14
                            color: root.accountInfo.color
                            font.bold: true
                        }
                    }
                }
            }

            //protection info box
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: protectionCol.implicitHeight + 30
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.topMargin: 20
                color: "#e3f2fd"
                radius: 8

                ColumnLayout {
                    id: protectionCol
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        spacing: 10

                        Rectangle {
                            width: 24
                            height: 24
                            color: "#2196f3"
                            radius: 12

                            Text {
                                anchors.centerIn: parent
                                text: "🛡"
                                font.pixelSize: 14
                            }
                        }

                        Text {
                            text: "Your account is protected"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#2c3e50"
                        }
                    }

                    Text {
                        text: "All accounts are FDIC insured up to $250,000 and protected with bank-level security."
                        font.pixelSize: 12
                        color: "#666666"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        Layout.leftMargin: 34
                    }
                }
            }

            //buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.topMargin: 30
                spacing: 15

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    text: "Back"

                    background: Rectangle {
                        color: "#ecf0f1"
                        radius: 8
                    }

                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 16
                        font.bold: true
                        color: "#2c3e50"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        accountController.previousStep()
                        root.goToAccountStep2()
                    }
                }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    text: "Confirm & Create Account"

                    background: Rectangle {
                        color: root.accountInfo.color
                        radius: 8
                    }

                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 16
                        font.bold: true
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        console.log("Creating account for user:", accountController.userId)
                        console.log("Account type:", accountController.accountType)
                        console.log("Account name:", accountController.accountName)
                        console.log("Daily limit:", accountController.dailyLimit)
                        console.log("Initial deposit:", accountController.initialDeposit)

                        accountController.createAccount()
                    }
                }
            }

            Item {
                Layout.preferredHeight: 20
            }
        }
    }

    //signal connections
    Connections {
        target: accountController

        function onAccountCreated(accountId) {
            console.log("✓ Account created successfully with ID:", accountId)
            successDialog.open()
        }

        function onErrorOccurred(error) {
            console.log("✗ Error creating account:", error)
            errorDialog.text = error
            errorDialog.open()
        }
    }

    //success dialog
    Dialog {
        id: successDialog
        title: "Success!"
        standardButtons: Dialog.Ok
        anchors.centerIn: parent
        modal: true

        Text {
            text: "Account created successfully!"
        }

        onAccepted: {
            root.goToHomeScreen()
        }
    }

    //error dialog
    Dialog {
        id: errorDialog
        property alias text: errorText.text
        title: "Error"
        standardButtons: Dialog.Ok
        anchors.centerIn: parent
        modal: true

        Text {
            id: errorText
        }
    }
}
