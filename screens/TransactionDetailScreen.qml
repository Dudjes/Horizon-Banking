import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#F7F9FC"

    //properties to receive transaction data
    property int transactionId: -1
    property int currentAccountId: -1

    //transaction data (loaded from database)
    property int senderId: -1
    property int receiverId: -1
    property real amount: 0
    property string category: ""
    property string description: ""
    property string status: ""
    property string createdAt: ""
    property bool isIncoming: false

    //account names (to be loaded)
    property string senderAccountName: ""
    property string senderAccountIban: ""
    property string receiverAccountName: ""
    property string receiverAccountIban: ""

    signal goBack()

    Component.onCompleted: {
        loadTransactionData()
    }

    function loadTransactionData() {
        if (transactionId <= 0) {
            console.error("Invalid transaction ID")
            return
        }

        //load transaction details
        var tx = dbManager.getTransactionById(transactionId)
        if (tx && tx.id) {
            senderId = tx.sender
            receiverId = tx.receiver
            amount = tx.amount
            category = tx.category
            description = tx.description
            status = tx.status
            createdAt = tx.created_at
            isIncoming = (receiverId === currentAccountId)

            //load account details
            loadAccountDetails()
        } else {
            console.error("Transaction not found:", transactionId)
        }
    }

    function loadAccountDetails() {
        console.log("Loading account details for sender:", senderId, "receiver:", receiverId)

        //load sender account details
        if (senderId > 0) {
            var senderAccount = dbManager.getAccountById(senderId)
            if (senderAccount && senderAccount.id) {
                senderAccountName = senderAccount.name
                senderAccountIban = senderAccount.iban
                console.log("Loaded sender:", senderAccountName, senderAccountIban)
            } else {
                console.error("Could not load sender account:", senderId)
                senderAccountName = "Unknown Account"
                senderAccountIban = "N/A"
            }
        }

        //load receiver account details
        if (receiverId > 0) {
            var receiverAccount = dbManager.getAccountById(receiverId)
            if (receiverAccount && receiverAccount.id) {
                receiverAccountName = receiverAccount.name
                receiverAccountIban = receiverAccount.iban
                console.log("Loaded receiver:", receiverAccountName, receiverAccountIban)
            } else {
                console.error("Could not load receiver account:", receiverId)
                receiverAccountName = "Unknown Account"
                receiverAccountIban = "N/A"
            }
        }
    }

    //header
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

            //back button
            MouseArea {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                cursorShape: Qt.PointingHandCursor
                onClicked: root.goBack()

                RowLayout {
                    spacing: 10
                    Text { text: "←"; color: "white"; font.pixelSize: 24; font.bold: true }
                    Text { text: "Transaction Details"; color: "white"; font.pixelSize: 16; font.bold: true }
                }
            }
        }
    }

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

            //transaction amount card
            Rectangle {
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.preferredHeight: 180
                radius: 15
                color: root.isIncoming ? "#4CAF50" : "#F44336"

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 15

                    //icon
                    Rectangle {
                        Layout.preferredWidth: 50
                        Layout.preferredHeight: 50
                        radius: 25
                        color: "white"
                        Layout.alignment: Qt.AlignHCenter

                        Text {
                            anchors.centerIn: parent
                            text: root.isIncoming ? "↑" : "↓"
                            font.pixelSize: 28
                            color: root.isIncoming ? "#4CAF50" : "#F44336"
                            font.bold: true
                        }
                    }

                    //amount
                    Text {
                        text: (root.isIncoming ? "+" : "-") + "$" + root.amount.toFixed(2)
                        color: "white"
                        font.pixelSize: 42
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }

                    //status badge
                    Rectangle {
                        Layout.preferredWidth: 100
                        Layout.preferredHeight: 28
                        radius: 14
                        color: "white"
                        Layout.alignment: Qt.AlignHCenter

                        Text {
                            anchors.centerIn: parent
                            text: root.status.charAt(0).toUpperCase() + root.status.slice(1)
                            font.pixelSize: 13
                            font.bold: true
                            color: root.status === "completed" ? "#4CAF50" :
                                   root.status === "pending" ? "#FF9800" : "#666666"
                        }
                    }
                }
            }

            //transaction details section
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.topMargin: 0
                Layout.bottomMargin: 20
                Layout.preferredHeight: detailsColumn.implicitHeight + 40
                radius: 15
                color: "white"

                ColumnLayout {
                    id: detailsColumn
                    width: parent.width - 40
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 20

                    //section title
                    Text {
                        text: "Transaction Information"
                        font.pixelSize: 18
                        font.bold: true
                        color: "#000000"
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#E0E0E0"
                    }

                    //from account
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "From"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 65
                            color: "#F5F5F5"
                            radius: 10

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10

                                Rectangle {
                                    Layout.preferredWidth: 35
                                    Layout.preferredHeight: 35
                                    radius: 17.5
                                    color: "#4169E1"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "🏦"
                                        font.pixelSize: 16
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: root.senderAccountName || "Loading..."
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: "#000000"
                                    }

                                    Text {
                                        text: root.senderAccountIban || ""
                                        font.pixelSize: 11
                                        color: "#666666"
                                    }
                                }
                            }
                        }
                    }

                    //arrow indicator
                    Text {
                        text: "↓"
                        font.pixelSize: 20
                        color: "#CCCCCC"
                        Layout.alignment: Qt.AlignHCenter
                    }

                    //to Account
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "To"
                            font.pixelSize: 13
                            color: "#666666"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 65
                            color: "#F5F5F5"
                            radius: 10

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10

                                Rectangle {
                                    Layout.preferredWidth: 35
                                    Layout.preferredHeight: 35
                                    radius: 17.5
                                    color: "#6A5ACD"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "🏦"
                                        font.pixelSize: 16
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: root.receiverAccountName || "Loading..."
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: "#000000"
                                    }

                                    Text {
                                        text: root.receiverAccountIban || ""
                                        font.pixelSize: 11
                                        color: "#666666"
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#E0E0E0"
                    }

                    //category
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        Text {
                            text: "Category"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.preferredWidth: 100
                        }

                        Text {
                            text: root.category
                            font.pixelSize: 14
                            font.bold: true
                            color: "#000000"
                            Layout.fillWidth: true
                        }
                    }

                    //description
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15
                        Layout.alignment: Qt.AlignTop

                        Text {
                            text: "Description"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.preferredWidth: 100
                            Layout.alignment: Qt.AlignTop
                        }

                        Text {
                            text: root.description || "No description"
                            font.pixelSize: 14
                            color: root.description ? "#000000" : "#999999"
                            font.italic: !root.description
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }

                    //date & time
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        Text {
                            text: "Date & Time"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.preferredWidth: 100
                        }

                        Text {
                            text: {
                                var date = new Date(root.createdAt)
                                return date.toLocaleDateString() + " at " +
                                       date.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'})
                            }
                            font.pixelSize: 14
                            color: "#000000"
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }

                    //transaction id
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15

                        Text {
                            text: "Transaction ID"
                            font.pixelSize: 14
                            color: "#666666"
                            Layout.preferredWidth: 100
                        }

                        Text {
                            text: "#" + root.transactionId
                            font.pixelSize: 14
                            color: "#4169E1"
                            font.family: "monospace"
                            Layout.fillWidth: true
                        }
                    }
                }
            }

            Item { Layout.preferredHeight: 30 }
        }
    }
}
