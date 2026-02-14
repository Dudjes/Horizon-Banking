import QtQuick 2.15
import QtQuick.Controls
import QtQuick.Layouts 1.15
import "qrc:/components"

Rectangle {
    signal goToHomeScreen()
    signal goToAccountStep2()

    property int userId: -1

    id: root
    anchors.fill: parent
    color: "#E5E9F0"

    ScrollView {
        anchors.fill: parent
        anchors.margins: 30
        clip: true
        ScrollBar.vertical.policy: ScrollBar.AsNeeded
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        contentWidth: availableWidth

        //main ui
        ColumnLayout {
            width: parent.width
            spacing: 40

            //back to dash
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                color: "transparent"

                RowLayout {
                    spacing: 10

                    Text {
                        text: "←"
                        color: "#4169E1"
                        font.pixelSize: 24
                        font.bold: true
                    }

                    Text {
                        text: qsTr("Back to dashboard")
                        color: "#4169E1"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: goToHomeScreen()
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onEntered: parent.opacity = 0.7
                    onExited: parent.opacity = 1.0
                }
            }

            //title and subtitle
            ColumnLayout {
                Layout.preferredWidth: parent.width * 0.8
                Layout.alignment: Qt.AlignHCenter
                spacing: 20

                Text {
                    text: "Choose Your Account"
                    color: "#1A202C"
                    font.pixelSize: 40
                    font.bold: true
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }

                Text {
                    text: "Select the account type that best fits your financial goals"
                    color: "#718096"
                    font.pixelSize: 18
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }

            //accounts
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                spacing: 20

                //account
                AccountChoices {
                    id: savings
                    mainColor: "#10B981"
                    accountType: "Savings Account"
                    apy: "2.5% APY"
                    bodyTitle: "Earn interest while keeping your money safe and accessible"
                    benefit1: "Up to 2.5% APY"
                    benefit2: "No monthly fees"
                    benefit3: "FDIC insured up to $250,000"
                    minDeposit: "$100"
                    icon: "🐷"

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            accountController.accountType = "savings"
                            if (accountController.validateStep1()) {
                                accountController.nextStep()
                                root.goToAccountStep2()
                            }
                        }
                    }
                }

                //account
                AccountChoices{
                    id: checking
                    mainColor: "#3B82F6"
                    accountType: "Checking Account"
                    apy: "0.1% APY"
                    bodyTitle: "Everyday banking with easy access to your money"
                    benefit1: "No minimum balance"
                    benefit2: "Free debit card"
                    benefit3: "Mobile check deposit"
                    minDeposit: "$0"
                    icon: "🏦"

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            accountController.accountType = "checking"
                            if (accountController.validateStep1()) {
                                accountController.nextStep()
                                root.goToAccountStep2()
                            }
                        }
                    }
                }

                //account
                AccountChoices{
                    id: hysavings
                    mainColor: "#F59E0B"
                    accountType: "High-Yield Savings"
                    apy: "4.2% APY"
                    bodyTitle: "Grow your savings faster with a premium interest rate"
                    benefit1: "Up to 4.2% APY"
                    benefit2: "No monthly maintenance fees"
                    benefit3: "FDIC insured up to $250,000"
                    minDeposit: "$500"
                    icon: "💰"

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            accountController.accountType = "hysavings"
                            if (accountController.validateStep1()) {
                                accountController.nextStep()
                                root.goToAccountStep2()
                            }
                        }
                    }
                }

                //account
                AccountChoices{
                    id: creditCard
                    mainColor: "#8B5CF6"
                    accountType: "Credit Card"
                    apy: "Variable APR"
                    bodyTitle: "Build credit and earn rewards on everyday purchases"
                    benefit1: "Cash-back rewards"
                    benefit2: "No annual fee"
                    benefit3: "Fraud protection"
                    minDeposit: "$0"
                    icon: "💳"

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            accountController.accountType = "creditcard"
                            if (accountController.validateStep1()) {
                                accountController.nextStep()
                                root.goToAccountStep2()
                            }
                        }
                    }
                }
            }
        }
    }
}
