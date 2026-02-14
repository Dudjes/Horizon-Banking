import QtQuick 2.15
import QtQuick.Controls
import QtQuick.Layouts 1.15
import "qrc:/components"

Rectangle {
    id: root
    anchors.fill: parent
    color: "white"

    signal goToHomeRequested
    signal goToLoginRequested
    property bool passwordsMatch: passwordInput.text === passwordInput2.text && passwordInput.text.length > 0
    property bool formValid:
        fistnameInput.text.length > 0 &&
        lastnameInput.text.length > 0 &&
        emailInput.text.length > 0 &&
        passwordInput.text.length > 0 &&
        passwordInput2.text.length > 0 &&
        passwordsMatch &&
        roleInput.currentIndex >= 0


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

        // Add ScrollView here
        ScrollView {
            anchors.fill: parent
            anchors.margins: 20
            clip: true

            // Optional: Customize scrollbar appearance
            ScrollBar.vertical.policy: ScrollBar.AsNeeded
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            contentWidth: availableWidth

            // Main content
            ColumnLayout {
                width: parent.width
                spacing: 15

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

                    MainTextEdit{
                        id: fistnameInput
                        placeholderText: "Enter your Firstname"
                    }
                    MainTextEdit{
                        id: lastnameInput
                        placeholderText: "Enter your Lastname"
                    }
                    MainTextEdit{
                        id: emailInput
                        placeholderText: "Enter your email"
                    }


                    MainTextEdit {
                        id: passwordInput
                        placeholderText: "Enter your Password"
                    }

                    ColumnLayout {
                        spacing: 6
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignHCenter

                        MainTextEdit {
                            id: passwordInput2
                            placeholderText: "Enter your Password again"
                        }

                        // Warning text when passwords don't match
                        Text {
                            visible: passwordInput2.text.length > 0 && !passwordsMatch
                            text: "⚠ Passwords do not match"
                            font.pixelSize: 12
                            color: "#E74C3C"
                            Layout.leftMargin: 5
                        }

                        // Success indicator when passwords match
                        Text {
                            visible: passwordsMatch
                            text: "✓ Passwords match"
                            font.pixelSize: 12
                            color: "#10B981"
                            Layout.leftMargin: 5
                        }
                    }



                    ComboBox {
                        id: roleInput
                        Layout.preferredWidth: 280
                        Layout.preferredHeight: 55
                        Layout.alignment: Qt.AlignHCenter

                        property int selectedIndex: 0

                        model: ["User", "Admin", "Moderator"] //choices
                        currentIndex: selectedIndex

                        onActivated: function(index) {
                            selectedIndex = index
                            console.log("Selected role:", model[index])
                        }

                        //styling
                        background: Rectangle {
                            color: "white"
                            border.color: "#ccc"
                            radius: 5
                        }
                    }

                    // Register button
                    Rectangle {
                        radius: 18
                        Layout.preferredWidth: 280
                        Layout.preferredHeight: 55
                        Layout.alignment: Qt.AlignHCenter

                        color: formValid ? "#4DA3FF" : "#9CA3AF"
                        opacity: formValid ? 1.0 : 0.6

                        Text {
                            anchors.centerIn: parent
                            text: "Register"
                            color: "white"
                            font.bold: true
                            font.pointSize: 16
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: formValid
                            cursorShape: formValid ? Qt.PointingHandCursor : Qt.ArrowCursor

                            onClicked: {
                                var selectedRole = roleInput.model[roleInput.selectedIndex]

                                var success = dbManager.createUser(
                                    fistnameInput.text,
                                    lastnameInput.text,
                                    emailInput.text,
                                    passwordInput.text,
                                    selectedRole
                                )

                                if (success) {
                                    console.log("User registered successfully!")
                                    root.goToLoginRequested()
                                } else {
                                    console.log("Registration failed!")
                                }
                            }
                        }
                    }

                }
            }
        }
    }
}
