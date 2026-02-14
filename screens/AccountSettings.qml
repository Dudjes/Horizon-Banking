import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#F7F9FC"

    property int accountId: -1
    property int userId: -1
    signal goBack()
    signal goToHomeScreen(int userId)

    // Account data properties
    property string accountName: ""
    property string accountIban: ""
    property string accountType: ""
    property real balance: 0
    property real dailyLimit: 0

    Component.onCompleted: {
        loadAccountData()
    }

    function loadAccountData() {
        if (accountId === -1) return

        var account = dbManager.getAccountById(accountId)
        if (account) {
            accountName = account.name || ""
            accountIban = account.iban || ""
            accountType = account.type || ""
            balance = account.balance || 0
            dailyLimit = account.dailyLimit || 0

            // Populate fields
            accountNameField.text = accountName
            dailyLimitField.text = dailyLimit.toString()
        }
    }

    function saveChanges() {
        // Validate fields
        if (accountNameField.text.trim() === "") {
            errorDialog.text = "Account name cannot be empty"
            errorDialog.open()
            return
        }

        var newDailyLimit = parseFloat(dailyLimitField.text)
        if (isNaN(newDailyLimit) || newDailyLimit < 0) {
            errorDialog.text = "Daily limit must be a valid positive number"
            errorDialog.open()
            return
        }

        if (newDailyLimit > 100000) {
            errorDialog.text = "Daily limit cannot exceed $100,000"
            errorDialog.open()
            return
        }

        // Update account info
        var success = dbManager.updateAccount(
            accountId,
            accountNameField.text.trim(),
            newDailyLimit
        )

        if (success) {
            successDialog.open()
        } else {
            errorDialog.text = "Failed to update account information."
            errorDialog.open()
        }
    }

    function deleteAccount() {
        deleteConfirmDialog.open()
    }

    // Get account type display name and color
    property var accountInfo: {
        var type = accountType.toLowerCase()

        if (type === "savings") {
            return {
                displayName: "Savings Account",
                color: "#10B981",
                icon: "🐷"
            }
        } else if (type === "checking") {
            return {
                displayName: "Checking Account",
                color: "#3B82F6",
                icon: "🏦"
            }
        } else if (type === "hysavings") {
            return {
                displayName: "High-Yield Savings",
                color: "#F59E0B",
                icon: "💰"
            }
        } else if (type === "creditcard") {
            return {
                displayName: "Credit Card",
                color: "#8B5CF6",
                icon: "💳"
            }
        }

        return {
            displayName: accountType,
            color: "#4169E1",
            icon: "💼"
        }
    }

    // Header
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 80
        color: root.accountInfo.color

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

            // Account Summary Card
            Rectangle {
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.preferredHeight: summaryColumn.implicitHeight + 40
                color: "white"
                radius: 15

                ColumnLayout {
                    id: summaryColumn
                    width: parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 20

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        Rectangle {
                            width: 50
                            height: 50
                            radius: 25
                            color: root.accountInfo.color
                            opacity: 0.2

                            Text {
                                anchors.centerIn: parent
                                text: root.accountInfo.icon
                                font.pixelSize: 24
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 5

                            Text {
                                text: root.accountInfo.displayName
                                font.pixelSize: 18
                                font.bold: true
                                color: "#1A202C"
                            }

                            Text {
                                text: accountIban
                                font.pixelSize: 13
                                color: "#718096"
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#E0E0E0"
                    }

                    // Balance Display (Read-only)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        Text {
                            text: "Current Balance"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "$" + balance.toFixed(2)
                            font.pixelSize: 18
                            font.bold: true
                            color: root.accountInfo.color
                        }
                    }
                }
            }

            // Editable Settings Section
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.preferredHeight: settingsColumn.implicitHeight + 40
                color: "white"
                radius: 15

                ColumnLayout {
                    id: settingsColumn
                    width: parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 20

                    Text {
                        text: "Account Settings"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#1A202C"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#E0E0E0"
                    }

                    // Account Name
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Account Name"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: accountNameField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter account name"

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? root.accountInfo.color : "#E0E0E0"
                                border.width: 1
                            }

                            padding: 12
                        }

                        Text {
                            text: "Give your account a name that's easy to remember"
                            font.pixelSize: 11
                            color: "#999999"
                        }
                    }

                    // Daily Limit
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Daily Transfer Limit"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        TextField {
                            id: dailyLimitField
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            placeholderText: "Enter daily limit"
                            inputMethodHints: Qt.ImhFormattedNumbersOnly

                            validator: RegularExpressionValidator {
                                regularExpression: /^\d*\.?\d{0,2}$/
                            }

                            background: Rectangle {
                                color: "#F5F5F5"
                                radius: 8
                                border.color: parent.activeFocus ? root.accountInfo.color : "#E0E0E0"
                                border.width: 1
                            }

                            leftPadding: 40
                            padding: 12

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 15
                                anchors.verticalCenter: parent.verticalCenter
                                text: "$"
                                font.pixelSize: 16
                                color: "#666666"
                            }
                        }

                        Text {
                            text: "Maximum allowed: $100,000"
                            font.pixelSize: 11
                            color: "#999999"
                        }
                    }

                    // Account Type (Read-only)
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Account Type"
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
                                text: root.accountInfo.displayName
                                font.pixelSize: 14
                                color: "#999999"
                            }
                        }
                    }

                    // IBAN (Read-only)
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "IBAN"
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
                                text: accountIban
                                font.pixelSize: 14
                                color: "#999999"
                                font.family: "monospace"
                            }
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
                        color: parent.pressed ? Qt.darker(root.accountInfo.color, 1.2) : root.accountInfo.color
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
                        text: "Once you delete this account, there is no going back. All transaction history will be permanently deleted."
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
            text: "Your account settings have been updated successfully!"
        }

        onAccepted: {
            loadAccountData() // Reload to show updated data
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

    // Delete Confirmation Dialog
    Dialog {
        id: deleteConfirmDialog
        title: "Delete Account"
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        modal: true

        ColumnLayout {
            spacing: 15

            Text {
                text: "Are you sure you want to delete this account?"
                font.pixelSize: 14
                font.bold: true
            }

            Text {
                text: "This action cannot be undone. All transaction history for this account will be permanently deleted."
                font.pixelSize: 12
                color: "#666666"
                wrapMode: Text.WordWrap
                Layout.preferredWidth: 300
            }
        }

        onAccepted: {
            var success = dbManager.deleteAccount(accountId)
            if (success) {
                root.goToHomeScreen(userId)
            } else {
                errorDialog.text = "Failed to delete account"
                errorDialog.open()
            }
        }
    }
}
