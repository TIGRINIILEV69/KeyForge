import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control
    required property string glyph
    required property string hint
    property bool shaded: false
    property int size: 20

    Accessible.name: hint
    ToolTip.visible: hovered && !down
    ToolTip.delay: 550
    ToolTip.text: hint
    width: 34
    height: 34
    padding: 0
    icon.source: "../assets/icons/" + glyph + ".svg"
    icon.width: size
    icon.height: size
    icon.color: down || hovered ? "#ffc373" : "#e4d7c6"
    background: Rectangle {
        radius: width / 2
        border.color: control.visualFocus ? "#ffb555" : control.shaded ? "#60503d" : "transparent"
        color: control.hovered ? "#463227" : control.shaded ? "#cc171517" : "transparent"
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
