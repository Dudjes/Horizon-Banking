import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15

Rectangle {
    id: mainAccount
    property string accountName
    property string accountIban
    property string accountType
    property real accountBalance
    signal accountClicked()

    readonly property color accountTypeColor: {
        switch (accountType.toLowerCase()) {
            case "savings":     return "#10B981"  // Green
            case "checking":    return "#3B82F6"  // Blue
            case "hysavings":   return "#F59E0B"  // Gold/Amber
            case "creditcard":  return "#8B5CF6"  // Purple
            default:            return "#4169E1"  // Default blue
        }
    }

    readonly property string displayAccountType: {
        switch (accountType.toLowerCase()) {
            case "savings":     return "Savings"
            case "checking":    return "Checking"
            case "hysavings":   return "High-Yield"
            case "creditcard":  return "Credit Card"
            default:            return accountType
        }
    }

    implicitWidth: 325
    implicitHeight: 140
    color: "transparent"

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: accountClicked()
    }

    Rectangle {
        width: 325
        height: 140
        radius: 20
        color: "white"
        anchors.horizontalCenter: parent.horizontalCenter

        //shadow effect
        layer.enabled: true
        layer.effect: ShaderEffect {
            property color shadowColor: "#10000000"
        }

        // Account type badge
        Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 15
            height: 28
            width: badgeText.width + 20
            radius: 14
            color: accountTypeColor

            Text {
                id: badgeText
                anchors.centerIn: parent
                text: displayAccountType
                font.pixelSize: 11
                font.bold: true
                color: "white"
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            RowLayout {
                spacing: 15

                Rectangle {
                    width: 45
                    height: 45
                    radius: 22.5
                    color: accountTypeColor
                    opacity: 0.2

                    Text {
                        anchors.centerIn: parent
                        text: {
                            switch (accountType.toLowerCase()) {
                                case "savings":     return "🐷"
                                case "checking":    return "🏦"
                                case "hysavings":   return "💰"
                                case "creditcard":  return "💳"
                                default:            return "💼"
                            }
                        }
                        font.pixelSize: 22
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: accountName
                        font.pixelSize: 18
                        font.bold: true
                        color: "#1A202C"
                    }

                    Text {
                        text: accountIban
                        font.pixelSize: 11
                        color: "#718096"
                    }
                }
            }

            Item { Layout.fillHeight: true }

            Text {
                text: "$" + accountBalance.toFixed(2)
                font.pixelSize: 28
                font.bold: true
                color: "#1A202C"
            }
        }
    }
}
