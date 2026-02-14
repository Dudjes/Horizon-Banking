import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "qrc:/components"

Rectangle {
    id: root
    anchors.fill: parent
    color: "#F7F9FC"

    property int userId: -1
    property string accountName: ""
    property string accountIban: ""
    property string accountType: ""
    property real accountBalance: 0
    property int accountId: -1

    signal goToHomeScreen()
    signal goToTransactionDetail(int transactionId)

    // Dynamic account info based on account type
    property var accountInfo: {
        var type = accountType.toLowerCase()

        if (type === "savings") {
            return {
                color: "#10B981",
                lightColor: "#34D399",
                apy: "2.5%"
            }
        } else if (type === "checking") {
            return {
                color: "#3B82F6",
                lightColor: "#60A5FA",
                apy: "0.1%"
            }
        } else if (type === "hysavings") {
            return {
                color: "#F59E0B",
                lightColor: "#FBBF24",
                apy: "4.2%"
            }
        } else if (type === "creditcard") {
            return {
                color: "#8B5CF6",
                lightColor: "#A78BFA",
                apy: "Variable APR"
            }
        }

        // Default fallback
        return {
            color: "#4169E1",
            lightColor: "#6A5ACD",
            apy: "2.5%"
        }
    }

    ListModel {
        id: transactionListModel
    }

    Component.onCompleted: {
        loadTransactions()
    }

    // Function to refresh account balance
    function refreshAccountBalance() {
        var accounts = dbManager.getUserAccounts(userId)
        for (var i = 0; i < accounts.length; i++) {
            if (accounts[i].iban === accountIban) {
                accountBalance = accounts[i].balance
                break
            }
        }
    }

    function loadTransactions() {
        var transactions = dbManager.getAccountTransactions(accountId)

        transactionListModel.clear()

        for(var i = 0; i < transactions.length; i++) {
            var tx = transactions[i]

            var isIncoming = (tx.receiver === accountId)
            var isOutgoing = (tx.sender === accountId)

            transactionListModel.append({
                transactionId: tx.id,
                senderId: tx.sender,
                receiverId: tx.receiver,
                amount: tx.amount,
                category: tx.category,
                description: tx.description,
                status: tx.status,
                createdAt: tx.created_at,
                isIncoming: isIncoming,
                displayAmount: (isIncoming ? "+" : "-") + tx.amount.toFixed(2)
            })
        }
    }

    // ===== Header (Fixed at top) =====
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 130
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.accountInfo.color }
            GradientStop { position: 1.0; color: root.accountInfo.lightColor }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            // Back button
            MouseArea {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                cursorShape: Qt.PointingHandCursor
                onClicked: root.goToHomeScreen()

                RowLayout {
                    spacing: 10
                    Text { text: "←"; color: "white"; font.pixelSize: 24; font.bold: true }
                    Text { text: "Back to Dashboard"; color: "white"; font.pixelSize: 14 }
                }
            }

            // Account info
            RowLayout {
                Layout.fillWidth: true
                spacing: 15

                Rectangle {
                    Layout.preferredWidth: 50
                    Layout.preferredHeight: 50
                    radius: 25
                    color: "white"

                    Text {
                        anchors.centerIn: parent
                        text: "🏦"
                        font.pixelSize: 24
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: accountName
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: accountIban
                        color: "white"
                        font.pixelSize: 12
                        opacity: 0.9
                    }
                }

                Item { width: 50; height: 1 }

                // Settings Icon Button
                MouseArea {
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 40
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        stack.push(accountSettings, {
                            accountId: root.accountId,
                            userId: root.userId
                        })
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 20
                        color: "white"
                        opacity: parent.pressed ? 0.7 : 0.9

                        Text {
                            anchors.centerIn: parent
                            text: "⚙"
                            font.pixelSize: 22
                            color: root.accountInfo.color
                        }
                    }
                }
            }
        }
    }

    // ===== Scrollable Content =====
    ScrollView {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        contentWidth: parent.width
        clip: true

        ColumnLayout {
            width: parent.width
            spacing: 0

            // ===== Balance Card =====
            Rectangle {
                Layout.fillWidth: true
                Layout.margins: 15
                Layout.preferredHeight: 160
                radius: 15
                color: root.accountInfo.color

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        text: "Available Balance"
                        color: "white"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "$" + accountBalance.toFixed(2)
                        color: "white"
                        font.pixelSize: 42
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "APY: " + root.accountInfo.apy
                        color: "white"
                        font.pixelSize: 12
                        opacity: 0.9
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }

            // ===== Send Money Button =====
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                Layout.preferredHeight: 50
                radius: 10
                color: root.accountInfo.color

                MouseArea{
                    anchors.fill: parent
                    onClicked: popup.open()
                    cursorShape: Qt.PointingHandCursor
                }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Text { text: "✈"; color: "white"; font.pixelSize: 18 }
                    Text { text: "Send Money"; color: "white"; font.pixelSize: 16; font.bold: true }
                }
            }

            // ===== Transaction History =====
            Text {
                Layout.leftMargin: 30
                Layout.topMargin: 25
                Layout.bottomMargin: 15
                text: "Transaction History"
                font.pixelSize: 18
                font.bold: true
                color: "#000000"
            }

            // Transaction List
            ListView {
                id: transactionListView
                Layout.fillWidth: true
                Layout.leftMargin: 15
                Layout.rightMargin: 15
                Layout.preferredHeight: 400
                spacing: 12
                clip: true

                model: transactionListModel

                delegate: Rectangle {
                    width: transactionListView.width
                    height: 80
                    color: "white"
                    radius: 12

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.goToTransactionDetail(model.transactionId)
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 12

                        // Icon
                        Rectangle {
                            Layout.preferredWidth: 45
                            Layout.preferredHeight: 45
                            radius: 22.5
                            color: model.isIncoming ? "#E8F5E9" : "#FFEBEE"

                            Text {
                                anchors.centerIn: parent
                                text: model.isIncoming ? "↑" : "↓"
                                font.pixelSize: 24
                                color: model.isIncoming ? "#4CAF50" : "#F44336"
                                font.bold: true
                            }
                        }

                        // Transaction Details
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: model.description || "Transaction"
                                font.pixelSize: 15
                                font.bold: true
                                color: "#000000"
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: model.category
                                font.pixelSize: 13
                                color: "#666666"
                            }

                            Text {
                                text: {
                                    // Format date nicely
                                    var date = new Date(model.createdAt)
                                    return date.toLocaleDateString() + " " + date.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'})
                                }
                                font.pixelSize: 11
                                color: "#999999"
                            }
                        }

                        // Amount
                        ColumnLayout {
                            spacing: 2
                            Layout.alignment: Qt.AlignVCenter

                            Text {
                                text: model.displayAmount
                                font.pixelSize: 18
                                font.bold: true
                                color: model.isIncoming ? "#4CAF50" : "#F44336"
                                Layout.alignment: Qt.AlignRight
                            }

                            Text {
                                text: model.status
                                font.pixelSize: 11
                                color: model.status === "completed" ? "#4CAF50" :
                                       model.status === "pending" ? "#FF9800" : "#999999"
                                Layout.alignment: Qt.AlignRight
                            }
                        }

                        // Arrow indicator
                        Text {
                            text: "›"
                            font.pixelSize: 20
                            color: "#CCCCCC"
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }

                // Empty state
                Text {
                    anchors.centerIn: parent
                    visible: transactionListModel.count === 0
                    text: "No transactions yet"
                    font.pixelSize: 14
                    color: "#999999"
                }
            }

            Item { Layout.preferredHeight: 20 }
        }
    }

    Popup {
        id: popup
        width: 350
        height: 750
        anchors.centerIn: parent
        modal: true
        padding: 0

        property var senderAccount: null

        ListModel {
            id: receiverAccountsModel
        }

        onOpened: {
            loadUserAccounts()
            // Reset form fields
            amountField.text = ""
            descriptionField.text = ""
            categoryComboBox.currentIndex = 0
            receiverComboBox.currentIndex = -1
        }

        function loadUserAccounts() {
            var accounts = dbManager.getUserAccounts(root.userId)

            if (accounts.length === 0) {
                console.log("No accounts found for user")
                return
            }

            // Find and set the CURRENT account as sender
            senderAccount = null
            for (var i = 0; i < accounts.length; i++) {
                if (accounts[i].iban === root.accountIban) {
                    senderAccount = accounts[i]
                    break
                }
            }

            // If current account not found, fallback to first account
            if (!senderAccount) {
                senderAccount = accounts[0]
            }

            // Clear and populate receiver accounts model
            receiverAccountsModel.clear()
            for (var j = 0; j < accounts.length; j++) {
                if (accounts[j].id !== senderAccount.id) {
                    receiverAccountsModel.append(accounts[j])
                    console.log("Added receiver account:", accounts[j].name, accounts[j].iban)
                }
            }

            console.log("Total receiver accounts:", receiverAccountsModel.count)
        }

        background: Rectangle {
            color: "white"
            radius: 15
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Header
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                Layout.margins: 20
                color: "transparent"

                RowLayout {
                    anchors.fill: parent

                    Text {
                        text: "Send Money"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#000000"
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item { Layout.fillWidth: true }

                    MouseArea {
                        Layout.preferredWidth: 35
                        Layout.preferredHeight: 35
                        Layout.alignment: Qt.AlignVCenter
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.close()

                        Rectangle {
                            anchors.fill: parent
                            radius: 17.5
                            color: "#E8E8E8"

                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                font.pixelSize: 20
                                color: "#666666"
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                color: "#E0E0E0"
            }

            // Scrollable Content
            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                Column {
                    width: parent.parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 20
                    topPadding: 20
                    bottomPadding: 20

                // Sender Account (non-interactive)
                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "From Account"
                        font.pixelSize: 13
                        color: "#666666"
                    }

                    Rectangle {
                        width: parent.width
                        height: 80
                        color: "#F5F5F5"
                        radius: 8

                        Column {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 4

                            Text {
                                text: popup.senderAccount ? popup.senderAccount.name : "Loading..."
                                font.pixelSize: 14
                                font.bold: true
                                color: "#000000"
                            }

                            Text {
                                text: popup.senderAccount ? popup.senderAccount.iban : ""
                                font.pixelSize: 12
                                color: "#666666"
                            }

                            Text {
                                text: popup.senderAccount ?
                                      "Balance: $" + popup.senderAccount.balance.toFixed(2) : ""
                                font.pixelSize: 12
                                color: "#4A90E2"
                                font.bold: true
                            }
                        }
                    }
                }

                // Receiver Account (ComboBox)
                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "To Account"
                        font.pixelSize: 13
                        color: "#666666"
                    }

                    ComboBox {
                        id: receiverComboBox
                        width: parent.width
                        height: 50
                        model: receiverAccountsModel
                        enabled: receiverAccountsModel.count > 0
                        textRole: "name"

                        delegate: ItemDelegate {
                            width: receiverComboBox.width

                            contentItem: Column {
                                spacing: 2
                                padding: 8

                                Text {
                                    text: model.name
                                    font.pixelSize: 14
                                    color: "#000000"
                                }

                                Text {
                                    text: model.iban
                                    font.pixelSize: 11
                                    color: "#666666"
                                }
                            }
                        }

                        contentItem: Text {
                            leftPadding: 12
                            text: {
                                if (receiverAccountsModel.count === 0) {
                                    return "No other accounts available"
                                }
                                return receiverComboBox.currentIndex >= 0 ?
                                       receiverAccountsModel.get(receiverComboBox.currentIndex).name :
                                       "Select account"
                            }
                            font.pixelSize: 14
                            color: receiverAccountsModel.count === 0 ? "#999999" : "#000000"
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: "white"
                            border.color: "#CCCCCC"
                            border.width: 1
                            radius: 8
                        }
                    }
                }

                // Amount Field
                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "Amount"
                        font.pixelSize: 13
                        color: "#666666"
                    }

                    TextField {
                        id: amountField
                        width: parent.width
                        height: 50
                        placeholderText: "0.00"
                        font.pixelSize: 14
                        inputMethodHints: Qt.ImhFormattedNumbersOnly

                        validator: RegularExpressionValidator {
                            regularExpression: /^\d*\.?\d{0,2}$/
                        }

                        background: Rectangle {
                            color: "white"
                            border.color: amountField.activeFocus ? "#4A90E2" : "#CCCCCC"
                            border.width: 1
                            radius: 8
                        }

                        leftPadding: 40

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 15
                            anchors.verticalCenter: parent.verticalCenter
                            text: "$"
                            font.pixelSize: 16
                            color: "#666666"
                        }
                    }

                    // Balance warning
                    Text {
                        visible: amountField.text.length > 0 &&
                                popup.senderAccount &&
                                parseFloat(amountField.text) > popup.senderAccount.balance
                        text: "⚠ Insufficient balance"
                        font.pixelSize: 12
                        color: "#E74C3C"
                    }

                    // Daily limit warning
                    Text {
                        visible: amountField.text.length > 0 &&
                                popup.senderAccount &&
                                parseFloat(amountField.text) > 0 &&
                                parseFloat(amountField.text) <= popup.senderAccount.balance &&
                                parseFloat(amountField.text) > popup.senderAccount.dailyLimit
                        text: "⚠ Amount exceeds daily limit of $" + (popup.senderAccount ? popup.senderAccount.dailyLimit.toFixed(2) : "0.00")
                        font.pixelSize: 12
                        color: "#FF9800"
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    // Daily limit info (always visible)
                    Text {
                        visible: popup.senderAccount && popup.senderAccount.dailyLimit
                        text: "Daily limit: $" + (popup.senderAccount ? popup.senderAccount.dailyLimit.toFixed(2) : "0.00")
                        font.pixelSize: 11
                        color: "#999999"
                    }
                }

                // Category Field
                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "Category"
                        font.pixelSize: 13
                        color: "#666666"
                    }

                    ComboBox {
                        id: categoryComboBox
                        width: parent.width
                        height: 50

                        model: ["Transfer", "Payment", "Shopping", "Bills", "Food & Dining", "Entertainment", "Transportation", "Other"]

                        contentItem: Text {
                            leftPadding: 12
                            text: categoryComboBox.displayText
                            font.pixelSize: 14
                            color: "#000000"
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: "white"
                            border.color: "#CCCCCC"
                            border.width: 1
                            radius: 8
                        }
                    }
                }

                // Description Field
                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "Description (Optional)"
                        font.pixelSize: 13
                        color: "#666666"
                    }

                    TextField {
                        id: descriptionField
                        width: parent.width
                        height: 50
                        placeholderText: "What's this for?"
                        font.pixelSize: 14

                        background: Rectangle {
                            color: "white"
                            border.color: descriptionField.activeFocus ? "#4A90E2" : "#CCCCCC"
                            border.width: 1
                            radius: 8
                        }

                        leftPadding: 15
                    }
                }

                // Spacing at bottom
                Item { width: 1; height: 10 }
            }
        }

            // Buttons (Fixed at bottom)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 90
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.bottomMargin: 20
                color: "transparent"

                RowLayout {
                    anchors.fill: parent
                    spacing: 12

                    Button {
                        text: "Cancel"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 50

                        onClicked: popup.close()

                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 15
                            color: "#666666"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: parent.pressed ? "#E0E0E0" : "#F5F5F5"
                            radius: 8
                            border.color: "#CCCCCC"
                            border.width: 1
                        }
                    }

                    Button {
                        text: "Transfer"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 50

                        enabled: amountField.text.length > 0 &&
                                parseFloat(amountField.text) > 0 &&
                                receiverComboBox.currentIndex >= 0 &&
                                popup.senderAccount &&
                                parseFloat(amountField.text) <= popup.senderAccount.balance &&
                                parseFloat(amountField.text) <= popup.senderAccount.dailyLimit

                        onClicked: {
                            var amount = parseFloat(amountField.text)
                            var receiver = receiverAccountsModel.get(receiverComboBox.currentIndex)
                            var category = categoryComboBox.currentText

                            console.log("=== Transfer Details ===")
                            console.log("From Account ID:", popup.senderAccount.id)
                            console.log("From:", popup.senderAccount.name, "(" + popup.senderAccount.iban + ")")
                            console.log("To Account ID:", receiver.id)
                            console.log("To:", receiver.name, "(" + receiver.iban + ")")
                            console.log("Amount: $", amount.toFixed(2))
                            console.log("Category:", category)
                            console.log("Description:", descriptionField.text)
                            console.log("=====================")

                            // Call DatabaseManager method to process the transfer
                            var result = dbManager.sendMoney(
                                popup.senderAccount.id,
                                receiver.id,
                                amount,
                                category,
                                descriptionField.text
                            )

                            if (result.success) {
                                console.log("✓ Transfer successful! Transaction ID:", result.transactionId)

                                // Refresh the account balance
                                root.refreshAccountBalance()

                                // Refresh transactions
                                root.loadTransactions()

                                // Close popup
                                popup.close()
                            }
                        }

                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 15
                            font.bold: true
                            color: parent.enabled ? "white" : "#999999"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: parent.enabled ? (parent.pressed ? "#3A7BC8" : "#4A90E2") : "#E0E0E0"
                            radius: 8
                        }
                    }
                }
            }
        }
    }
}
