import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "qrc:/components"

Rectangle {
    signal goToHomeScreen()
    signal goToAccountStep1()
    signal goToAccountStep3()

    property int userId: -1

    id: root
    anchors.fill: parent
    color: "grey"

    //validation
    property bool step2Valid:
        accountController.accountName.length > 0 &&
        accountController.dailyLimit > 0 &&
        (
            accountController.accountType !== "savings" &&
            accountController.accountType !== "hysavings"
            ||
            accountController.initialDeposit > 0
        )

    //account properties based on accountType
    property var accountInfo: {
        var type = accountController.accountType

        if (type === "savings") {
            return {
                title: "Savings Account",
                color: "#00c853",
                lightColor: "#00e676",
                description: "Earn interest while keeping your money safe\nand accessible",
                features: [
                    "Up to 2.5% APY",
                    "No monthly fees",
                    "FDIC insured up to $250,000",
                    "Free online transfers"
                ],
                minDeposit: "$100"
            }
        } else if (type === "checking") {
            return {
                title: "Checking Account",
                color: "#2196F3",
                lightColor: "#64B5F6",
                description: "Everyday banking with easy access\nto your money",
                features: [
                    "No minimum balance",
                    "Free debit card",
                    "Mobile check deposit",
                    "Unlimited transactions"
                ],
                minDeposit: "$0"
            }
        } else if (type === "hysavings") {
            return {
                title: "High-Yield Savings Account",
                color: "#FFD700",
                lightColor: "#FFE55C",
                description: "Grow your savings faster with a\npremium interest rate",
                features: [
                    "Up to 4.2% APY",
                    "No monthly maintenance fees",
                    "FDIC insured up to $250,000",
                    "Competitive interest rates"
                ],
                minDeposit: "$500"
            }
        } else if (type === "creditcard") {
            return {
                title: "Credit Card",
                color: "#9C27B0",
                lightColor: "#BA68C8",
                description: "Build credit and earn rewards on\neveryday purchases",
                features: [
                    "Cash-back rewards",
                    "No annual fee",
                    "Fraud protection",
                    "Build credit history"
                ],
                minDeposit: "N/A"
            }
        }

        //default
        return {
            title: "Account",
            color: "#757575",
            lightColor: "#BDBDBD",
            description: "Manage your finances",
            features: ["Feature 1", "Feature 2"],
            minDeposit: "$0"
        }
    }

    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: parent.width
            spacing: 20

            //header
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 120
                color: "#3d5afe"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 10

                    Text {
                        text: "← Back to Account Types"
                        color: "white"
                        font.pixelSize: 14

                        MouseArea{
                            anchors.fill: parent
                            onClicked: {
                                accountController.previousStep()
                                root.goToAccountStep1()
                            }
                        }
                    }

                    Text {
                        text: "Set Up Your " + root.accountInfo.title
                        color: "white"
                        font.pixelSize: 22
                        font.bold: true
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            //main content
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: parent.width * 0.90
                Layout.preferredHeight: contentLayout.implicitHeight
                color: "white"
                radius: 30

                ColumnLayout {
                    id: contentLayout
                    width: parent.width
                    spacing: 0

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 180
                        color: root.accountInfo.color
                        radius: 12

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: parent.radius
                            color: parent.color
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 15
                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                width: 60
                                height: 60
                                color: root.accountInfo.lightColor
                                radius: 30
                                opacity: 0.3
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: root.accountInfo.title
                                color: "white"
                                font.pixelSize: 24
                                font.bold: true
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: root.accountInfo.description
                                color: "white"
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    //account Features
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.margins: 30
                        spacing: 20

                        Text {
                            text: "Account Features"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        //feature items
                        Repeater {
                            model: root.accountInfo.features

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Rectangle {
                                    width: 24
                                    height: 24
                                    color: "transparent"
                                    border.color: root.accountInfo.color
                                    border.width: 2
                                    radius: 12

                                    Text {
                                        anchors.centerIn: parent
                                        text: "✓"
                                        color: root.accountInfo.color
                                        font.pixelSize: 16
                                        font.bold: true
                                    }
                                }

                                Text {
                                    text: modelData
                                    font.pixelSize: 14
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }

                    //account nickname
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 30
                        Layout.rightMargin: 30
                        Layout.topMargin: 10
                        spacing: 8

                        Text {
                            text: "Account Nickname"
                            font.pixelSize: 14
                            font.bold: true
                        }

                        TextField {
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            background: Rectangle {
                                color: "#f5f5f5"
                                radius: 6
                                border.color: "#e0e0e0"
                                border.width: 1
                            }
                            padding: 12

                            text: accountController.accountName
                            onTextChanged: {
                                accountController.accountName = text
                            }
                        }

                        Text {
                            text: "Give your account a name that's easy to remember"
                            font.pixelSize: 12
                            color: "#666666"
                        }
                    }

                    //daily limit
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 30
                        Layout.rightMargin: 30
                        Layout.topMargin: 10
                        spacing: 8

                        Text {
                            text: "Daily limit"
                            font.pixelSize: 14
                            font.bold: true
                        }

                        TextField {
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            inputMethodHints: Qt.ImhDigitsOnly
                            background: Rectangle {
                                color: "#f5f5f5"
                                radius: 6
                                border.color: "#e0e0e0"
                                border.width: 1
                            }
                            padding: 12

                            text: accountController.dailyLimit.toString()
                            onTextChanged: {
                                accountController.dailyLimit = parseInt(text)
                            }
                        }

                        Text {
                            text: "Maximum is $100,000"
                            font.pixelSize: 12
                            color: "#666666"
                        }
                    }

                    //initial deposit
                    ColumnLayout {

                        Layout.fillWidth: true
                        Layout.leftMargin: 30
                        Layout.rightMargin: 30
                        Layout.topMargin: 20
                        spacing: 8

                        Text {
                            text: "Initial Deposit"
                            font.pixelSize: 14
                            font.bold: true
                        }

                        TextField {
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            inputMethodHints: Qt.ImhDigitsOnly

                            background: Rectangle {
                                color: "#f5f5f5"
                                radius: 6
                                border.color: "#e0e0e0"
                                border.width: 1
                            }

                            padding: 12

                            text: accountController.initialDeposit > 0
                                  ? accountController.initialDeposit.toString()
                                  : ""

                            onTextChanged: {
                                accountController.initialDeposit = parseFloat(text) || 0
                            }
                        }

                        Text {
                            text: "Minimum deposit: " + root.accountInfo.minDeposit
                            font.pixelSize: 12
                            color: "#666666"
                        }
                    }

                    //waht next
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.margins: 30
                        Layout.topMargin: 20
                        Layout.preferredHeight: contentCol.implicitHeight + 30
                        color: "#e3f2fd"
                        radius: 8

                        ColumnLayout {
                            id: contentCol
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 10

                            RowLayout {
                                spacing: 10

                                Text {
                                    text: "📄"
                                    font.pixelSize: 20
                                }

                                Text {
                                    text: "What happens next?"
                                    font.pixelSize: 14
                                    font.bold: true
                                }
                            }

                            Text {
                                text: "• Your account will be created instantly\n• Fund directly to transfer funds now"
                                font.pixelSize: 12
                                color: "#333333"
                                Layout.leftMargin: 35
                            }
                        }
                    }


                    MainButton{
                        id: mainButton
                        mainText: "Continue"
                        textColor: "white"
                        buttonColor: step2Valid ? "lightgreen" : "#BDBDBD"
                        enabled: step2Valid
                        opacity: step2Valid ? 1.0 : 0.6
                        Layout.bottomMargin: 20

                        MouseArea {
                            anchors.fill: parent
                            enabled: step2Valid

                            onClicked: {
                                if (accountController.validateStep2()) {
                                    accountController.nextStep()
                                    root.goToAccountStep3()
                                }
                            }
                        }

                    }
                }
            }
        }
    }
}
