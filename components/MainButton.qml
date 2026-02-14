import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Rectangle {
    id: mainButton
    property alias mainText: mainText.text
    property alias textColor: mainText.color
    property alias buttonColor: mainButton.color
    signal clicked()

    color: "#4DA3FF"
    radius: 18
    Layout.preferredWidth: 280
    Layout.preferredHeight: 60
    Layout.alignment: Qt.AlignHCenter

    Text {
        id: mainText
        anchors.centerIn: parent
        text: "text"
        color: "black"
        font.bold: true
        font.pointSize: 16
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            mainButton.clicked
        }
    }
}
