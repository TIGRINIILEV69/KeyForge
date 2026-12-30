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
            GradientStop { position: 0; color: box.checked ? box.palette.light : box.palette.base }
            GradientStop { position: 0.6; color: box.checked ? box.palette.highlight : box.palette.base }
            GradientStop { position: 1; color: box.checked ? box.palette.dark : box.palette.base }
        }
        border.color: box.checked ? Qt.tint(box.palette.light, "#44ffffff") : box.palette.midlight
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
        color: box.down ? box.palette.mid : box.hovered ? box.palette.alternateBase : box.palette.button
        border.color: box.visualFocus ? "white" : box.hovered ? box.palette.midlight : box.palette.mid
    }
    contentItem: Text {
        leftPadding: box.indicator.width + box.spacing
        verticalAlignment: Text.AlignVCenter
        color: box.palette.text
        text: box.text
        font.pixelSize: 15
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: box.sample
            color: box.palette.placeholderText
            font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
            font.pixelSize: 13
        }
    }
    HoverHandler { cursorShape: box.last ? Qt.ForbiddenCursor : Qt.PointingHandCursor }
}
