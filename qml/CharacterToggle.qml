import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Controls.impl

CheckBox {
    id: box
    required property string sample
    required property int flag
    required property int groups
    signal change(int newGroups)

    readonly property bool last: groups === flag
    checked: (groups & flag) !== 0
    nextCheckState: function() {
        if (!last)
            change(groups ^ flag)
        return checked ? Qt.Checked : Qt.Unchecked
    }
    Accessible.description: last ? "At least one character type is required" : sample
    ToolTip.visible: last && hovered
    ToolTip.delay: 350
    ToolTip.text: "Keep at least one character type"
    padding: 13
    spacing: 10
    implicitHeight: 49
    indicator: Rectangle {
        x: box.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        width: 19
        height: 19
        radius: 5
        gradient: Gradient {
            GradientStop { position: 0; color: box.checked ? box.palette.light : "#171618" }
            GradientStop { position: 0.6; color: box.checked ? box.palette.highlight : "#171618" }
            GradientStop { position: 1; color: box.checked ? box.palette.dark : "#171618" }
        }
        border.color: box.checked ? Qt.tint(box.palette.light, "#44ffffff") : "#716459"
        ColorImage {
            visible: box.checked
            color: box.palette.highlightedText
            anchors.centerIn: parent
            source: "../assets/icons/check.svg"
            sourceSize: Qt.size(17, 17)
        }
    }
    background: Rectangle {
        radius: 8
        color: box.down ? "#383438" : box.hovered ? "#302c2e" : "#242223"
        border.color: box.visualFocus ? "white" : box.hovered ? Qt.tint(box.palette.highlight, "#33ffffff") : "#463f39"
    }
    contentItem: Text {
        leftPadding: box.indicator.width + box.spacing
        verticalAlignment: Text.AlignVCenter
        color: "#f4eade"
        text: box.text
        font.pixelSize: 15
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: box.sample
            color: "#b1a69a"
            font.family: "monospace"
            font.pixelSize: 13
        }
    }
    HoverHandler { cursorShape: box.last ? Qt.ForbiddenCursor : Qt.PointingHandCursor }
}
