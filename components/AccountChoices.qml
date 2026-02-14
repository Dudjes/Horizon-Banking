import QtQuick 2.15
import QtQuick.Controls
import QtQuick.Layouts 1.15

//account
Rectangle {
    id: accountChoices

    property alias mainColor: mainColor.color
    property alias accountType: accountType.text
    property alias apy: apy.text //not required
    property alias bodyTitle: bodyTitle.text
    property alias benefit1: benefit1.text
    property alias benefit2: benefit2.text
    property alias benefit3: benefit3.text
    property alias minDeposit: minDeposit.text
    property alias icon: icon.text

    signal clicked()
    signal goToAccountStep2()

    Layout.fillWidth: true
    Layout.preferredHeight: 350
    radius: 15
    color: "white"

    MouseArea{
        anchors.fill: parent
        onClicked: {
            accountChoices.clicked()
            goToAccountStep2()
            console.log('helo')
        }
    }

    //account header
    Rectangle {
        id: mainColor
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height * 0.3
        color: "#2ecc71"
        radius: 15

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.radius
            color: parent.color
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            //icon
            Rectangle {
                Layout.preferredWidth: 50
                Layout.preferredHeight: 50
                radius: 10
                color: Qt.darker(mainColor.color, 1.1)

                Text {
                    id: icon
                    anchors.centerIn: parent
                    text: "🐷"
                    font.pointSize: 24
                }
            }

            //title and apy
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    id: accountType
                    text: "Savings Account"
                    font.pointSize: 18
                    font.bold: true
                    color: "white"
                }

                Text {
                    id: apy
                    text: "2.5% APY"
                    font.pointSize: 12
                    color: "white"
                }
            }
        }
    }

    //accout body
    ColumnLayout {
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.3 + 20
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 20
        spacing: 15

        //description
        Text {
            id: bodyTitle
            text: "Earn interest while keeping your money safe and accessible"
            font.pointSize: 12
            font.bold: true
            color: "#2c3e50"
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        //benefits list
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            //benefit 1
            RowLayout {
                spacing: 10

                Text {
                    text: "✓"
                    font.pointSize: 14
                    font.bold: true
                    color: mainColor.color
                }

                Text {
                    id: benefit1
                    text: "Up to 2.5% APY"
                    font.pointSize: 11
                    color: "#2c3e50"
                    Layout.fillWidth: true
                }
            }

            //benefit 2
            RowLayout {
                spacing: 10

                Text {
                    text: "✓"
                    font.pointSize: 14
                    font.bold: true
                    color: mainColor.color
                }

                Text {
                    id: benefit2
                    text: "No monthly fees"
                    font.pointSize: 11
                    color: "#2c3e50"
                    Layout.fillWidth: true
                }
            }

            //benefit 3
            RowLayout {
                spacing: 10

                Text {
                    text: "✓"
                    font.pointSize: 14
                    font.bold: true
                    color: mainColor.color
                }

                Text {
                    id: benefit3
                    text: "FDIC insured up to $250,000"
                    font.pointSize: 11
                    color: "#2c3e50"
                    Layout.fillWidth: true
                }
            }
        }

        Item { Layout.fillHeight: true } //Spacer

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: "#e0e0e0"
        }

        RowLayout{
            //minimum deposit
            spacing: 10
            Text {
                text: "Minimum deposit: "
                font.pointSize: 11
                color: "#2c3e50"
                textFormat: Text.RichText
            }
            Text {
                id: minDeposit
                text: "$100"
                font.pointSize: 11
                font.bold: true
                color: "#2c3e50"
                textFormat: Text.RichText
            }
        }
    }
}
