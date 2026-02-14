import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#F7F9FC"

    property int userId: -1
    signal goBack()
    signal goToHomeRequested()

    // User data properties
    property string firstname: ""
    property string lastname: ""
    property string email: ""
    property string role: ""
    property string createdAt: ""

    Component.onCompleted: {
        loadUserData()
    }

    function loadUserData() {
        if (userId === -1) return

        var user = dbManager.getUser(userId)
        if (user) {
            firstname = user.firstname || ""
            lastname = user.lastname || ""
            email = user.email || ""
            role = user.role || ""
            createdAt = user.created_at || ""

            // Populate fields
            firstnameField.text = firstname
            lastnameField.text = lastname
            emailField.text = email
        }
    }

    function saveChanges() {
        // Validate fields
        if (firstnameField.text.trim() === "") {
            errorDialog.text = "First name cannot be empty"
            errorDialog.open()
            return
        }

        if (lastnameField.text.trim() === "") {
            errorDialog.text = "Last name cannot be empty"
            errorDialog.open()
            return
        }

        if (emailField.text.trim() === "") {
            errorDialog.text = "Email cannot be empty"
            errorDialog.open()
            return
        }

        // Check if password fields are filled
        var updatePassword = oldPasswordField.text.length > 0

        if (updatePassword) {
            if (newPasswordField.text.length === 0) {
                errorDialog.text = "Please enter a new password"
                errorDialog.open()
                return
            }

            if (newPasswordField.text !== confirmPasswordField.text) {
                errorDialog.text = "New passwords do not match"
                errorDialog.open()
                return
            }
        }

        // Update user info
        var success = dbManager.updateUser(
            userId,
            firstnameField.text.trim(),
            lastnameField.text.trim(),
            emailField.text.trim(),
            updatePassword ? oldPasswordField.text : null,
            updatePassword ? newPasswordField.text : null
        )

        if (success) {
            successDialog.open()
            // Clear password fields
            oldPasswordField.text = ""
            newPasswordField.text = ""
            confirmPasswordField.text = ""
        } else {
            errorDialog.text = "Failed to update user information. Please check your current password."
            errorDialog.open()
        }
    }

    function deleteAccount() {
        deleteConfirmDialog.open()
    }

    // Header
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 80
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#4169E1" }
            GradientStop { position: 1.0; color: "#6A5ACD" }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 10

            MouseArea {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                cursorShape: Qt.PointingHandCursor
                onClicked: root.goBack()

                RowLayout {
                    spacing: 10
                    Text { text: "←"; color: "white"; font.pixelSize: 24; font.bold: true }
                    Text { text: "Account Settings"; color: "white"; font.pixelSize: 16; font.bold: true }
                }
            }
        }
    }

    // Scrollable content
    ScrollView {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        contentWidth: availableWidth
        clip: true
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: parent.width
            spacing: 20

            // Profile Information Section
            Rectangle {
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.preferredHeight: profileInfoColumn.implicitHeight + 40
                color: "white"
                radius: 15

                ColumnLayout {
                    id: profileInfoColumn
                    width: parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 20

                    Text {
                        text: "Profile Information"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#1A202C"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#E0E0E0"
                    }

                    // First Name
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "First Name"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: firstnameField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter first name"

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? "#4169E1" : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }
                    }

                    // Last Name
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Last Name"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: lastnameField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter last name"

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? "#4169E1" : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }
                    }

                    // Email
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Email"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: emailField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter email"

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? "#4169E1" : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }
                    }

                    // Role (Read-only)
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Role"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 50
                            color: "#F0F0F0"
                            radius: 8
                            border.color: "#E0E0E0"
                            border.width: 1

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.role
                                font.pixelSize: 14
                                color: "#999999"
                            }
                        }
                    }
                }
            }

            // Change Password Section
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.preferredHeight: passwordColumn.implicitHeight + 40
                color: "white"
                radius: 15

                ColumnLayout {
                    id: passwordColumn
                    width: parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 20

                    Text {
                        text: "Change Password"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#1A202C"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#E0E0E0"
                    }

                    Text {
                        text: "Leave blank if you don't want to change your password"
                        font.pixelSize: 12
                        color: "#718096"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    // Current Password
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Current Password"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: oldPasswordField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter current password"
                            echoMode: TextInput.Password

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? "#4169E1" : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }
                    }

                    // New Password
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "New Password"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: newPasswordField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter new password"
                            echoMode: TextInput.Password

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? "#4169E1" : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }
                    }

                    // Confirm New Password
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Confirm New Password"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: confirmPasswordField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Confirm new password"
                            echoMode: TextInput.Password

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? "#4169E1" : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }

                        // Password match indicator
                        Text {
                            visible: newPasswordField.text.length > 0 && confirmPasswordField.text.length > 0
                            text: newPasswordField.text === confirmPasswordField.text ? "✓ Passwords match" : "⚠ Passwords do not match"
                            font.pixelSize: 12
                            color: newPasswordField.text === confirmPasswordField.text ? "#10B981" : "#E74C3C"
                        }
                    }
                }
            }

            // Action Buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.topMargin: 10
                spacing: 15

                Button {
                    text: "Save Changes"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50

                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 15
                        font.bold: true
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: parent.pressed ? "#3A5FCE" : "#4169E1"
                        radius: 10
                    }

                    onClicked: saveChanges()
                }
            }

            // Danger Zone
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.topMargin: 20
                Layout.preferredHeight: dangerColumn.implicitHeight + 40
                color: "#FFF5F5"
                radius: 15
                border.color: "#FEB2B2"
                border.width: 1

                ColumnLayout {
                    id: dangerColumn
                    width: parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 15

                    Text {
                        text: "Danger Zone"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#C53030"
                    }

                    Text {
                        text: "Once you delete your account, there is no going back. Please be certain."
                        font.pixelSize: 13
                        color: "#742A2A"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Button {
                        text: "Delete Account"
                        Layout.preferredHeight: 45

                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 14
                            font.bold: true
                            color: "#C53030"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: parent.pressed ? "#FEB2B2" : "white"
                            radius: 8
                            border.color: "#C53030"
                            border.width: 2
                        }

                        onClicked: deleteAccount()
                    }
                }
            }

            Item { Layout.preferredHeight: 30 }
        }
    }

    // Success Dialog
    Dialog {
        id: successDialog
        title: "Success"
        standardButtons: Dialog.Ok
        anchors.centerIn: parent
        modal: true

        Text {
            text: "Your account information has been updated successfully!"
        }
    }

    // Error Dialog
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

    //delete confirmation dialog
    Dialog {
        id: deleteConfirmDialog
        title: "Delete Account"
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        modal: true

        ColumnLayout {
            spacing: 15

            Text {
                text: "Are you sure you want to delete your account?"
                font.pixelSize: 14
                font.bold: true
            }

            Text {
                text: "This action cannot be undone. All your data including accounts and transactions will be permanently deleted."
                font.pixelSize: 12
                color: "#666666"
                wrapMode: Text.WordWrap
                Layout.preferredWidth: 300
            }
        }

        onAccepted: {
            var success = dbManager.deleteUser(userId)
            if (success) {
                // Navigate to login or show success message
                root.goToHomeRequested()
            } else {
                errorDialog.text = "Failed to delete account"
                errorDialog.open()
            }
        }
    }
}
