import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15

Rectangle {
    id: mainTextEdit
    property alias placeholderText: textField.placeholderText
    property alias text: textField.text

    color: "white"
    radius: 18
    Layout.preferredWidth: 280
    Layout.preferredHeight: 55
    Layout.alignment: Qt.AlignHCenter

    TextField {
        id: textField
        anchors.fill: parent
        anchors.margins: 10
        placeholderText: ""
        color: "black"
        font.pointSize: 14
        background: Rectangle {
            color: "transparent"
        }
        text: ""
    }
}
