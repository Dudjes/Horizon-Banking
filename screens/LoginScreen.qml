import QtQuick 2.15
import QtQuick.Controls
import QtQuick.Layouts 1.15
import "qrc:/components"

Rectangle {
    id: root
    anchors.fill: parent
    color: "white"

    signal goToHomeRequested
    signal goToRegisterRequested
    signal loginSuccessful(int userId)
    signal onGoToHomeScreenRequested

    // Gradient background with margin
    Rectangle {
        anchors.fill: parent
        anchors.margins: 30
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

        // Main content
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Layout.alignment: verticalCenter

            // Back button
            Text {
                text: qsTr("← Back")
                color: "white"
                font.pointSize: 14

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        console.log("Back button clicked")
                        goToHomeRequested()
                    }
                }
            }

            // Logo, title and subtitle
            ColumnLayout {
                spacing: 15
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                Layout.topMargin: 50

                // Logo
                Rectangle {
                    width: 120
                    height: 120
                    radius: width / 2
                    color: "#4DA3FF"
                    border.color: "white"
                    border.width: 3
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        text: "HB"
                        font.pointSize: 40
                        font.bold: true
                        color: "white"
                    }
                }

                Text {
                    text: "Welcome Back"
                    font.pointSize: 22
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }

                Text {
                    text: "Your money, clearly managed"
                    font.pointSize: 13
                    color: "lightgray"
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
            }

            // Form section
            ColumnLayout {
                spacing: 40
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                Layout.bottomMargin: 80

                // User inputs
                MainTextEdit{
                    id: emailInput
                    placeholderText: "Enter your Email"
                }
                MainTextEdit{
                    id: passwordInput
                    placeholderText: "Enter your Password"
                }

                // Error message
                Text {
                    id: errorMessage
                    text: ""
                    color: "#FF6B6B"
                    font.pointSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                    visible: text !== ""
                }

                // Login button
                Rectangle {
                    color: "#4DA3FF"
                    radius: 18
                    Layout.preferredWidth: 280
                    Layout.preferredHeight: 55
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
                            errorMessage.text = ""

                            //validation
                            if(emailInput.text === "" || passwordInput.text === ""){
                                errorMessage.text = "Please fill all fields"
                                return
                            }

                            // Attempt login

                            //try to login
                            var userId = dbManager.loginUser(emailInput.text, passwordInput.text)

                            if (userId > 0) {
                                console.log("Login successful! User ID:", userId)
                                loginSuccessful(userId)
                            } else if (userId === 0) {
                                errorMessage.text = "Invalid email or password"
                            } else {
                                errorMessage.text = "Login error - please try again"
                            }
                        }
                    }
                }

                // Register link
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 5

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "Don't have an account?"
                        color: "white"
                        font.pointSize: 12
                    }

                    Text {
                        text: "Register"
                        color: "white"
                        font.pointSize: 12
                        font.bold: true
                        font.underline: true

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                goToRegisterRequested()
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }
        }
    }
}
