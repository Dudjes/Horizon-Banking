import QtQuick 2.15
import QtQuick.Controls
import QtQuick.Layouts 1.15

Item {
    anchors.fill: parent

    signal goToLoginRequested
    signal goToRegisterRequested
    signal goToHomeScreen



    //white background
    Rectangle {
        anchors.fill: parent
        color: "white"
    }

    //gradient background with rounded corners
    Rectangle {
        id: gradientRect
        anchors.fill: parent
        anchors.margins: Math.round(parent.width * 0.03)
        radius: 20
        clip: true

        gradient: Gradient {
            GradientStop { position: 0.10; color: "#293173" }
            GradientStop { position: 0.37; color: "#2D367F" }
            GradientStop { position: 0.50; color: "#2B2A65" }
            GradientStop { position: 0.60; color: "#3F3E6D" }
            GradientStop { position: 0.73; color: "#394CDB" }
            GradientStop { position: 0.85; color: "#3164FE" }
            GradientStop { position: 0.93; color: "#3E79FF" }
            GradientStop { position: 1.00; color: "#2C76FF" }
        }

        // Main UI
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 30

            // Circle Logo + Title + Subtitle
            ColumnLayout {
                spacing: 15
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true


                //quick go to user dash !!REMOVE AFTER BUILDING COMPLETION!!
                Text {
                    text: "Go to dash"

                    MouseArea{
                        anchors.fill: parent
                        onClicked: {
                            goToHomeScreen()
                        }
                    }
                }


                // Simplified logo circle without image for testing
                Rectangle {
                    width: 150
                    height: 150
                    radius: width / 2
                    color: "#4DA3FF"
                    border.color: "white"
                    border.width: 3
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        text: "HB"
                        font.pointSize: 48
                        font.bold: true
                        color: "white"
                    }
                }

                Text {
                    text: "Horizon Banking"
                    font.pointSize: 24
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
                Text {
                    text: "Your money, clearly managed"
                    font.pointSize: 14
                    color: "lightgray"
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
            }

            // Secondary titles
            ColumnLayout {
                spacing: 5
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true

                Text {
                    text: "Welcome back"
                    font.pointSize: 22
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
                Text {
                    text: "Access your account securely"
                    font.pointSize: 13
                    color: "lightgray"
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
            }

            // Buttons
            ColumnLayout {
                spacing: 15
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true

                Rectangle {
                    color: "#4DA3FF"
                    radius: 18
                    Layout.preferredWidth: 280
                    Layout.preferredHeight: 60
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Login"
                        color: "white"
                        font.bold: true
                        font.pointSize: 16
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            console.log("Login button clicked")
                            goToLoginRequested()
                        }
                    }
                }

                Rectangle {
                    color: "white"
                    radius: 18
                    Layout.preferredWidth: 280
                    Layout.preferredHeight: 60
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Register"
                        color: "black"
                        font.bold: true
                        font.pointSize: 16
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            console.log("Register button clicked")
                            goToRegisterRequested()
                        }
                    }
                }
            }

            // Footer
            Text {
                text: qsTr("Secure • Fast • Reliable")
                font.pointSize: 12
                color: "lightgray"
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }
}
