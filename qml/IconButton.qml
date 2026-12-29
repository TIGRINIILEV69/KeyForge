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
    icon.color: down || hovered ? palette.brightText : "#c2dcec"
    background: Rectangle {
        radius: width / 2
        border.color: control.visualFocus ? control.palette.brightText
                    : control.shaded ? control.palette.mid : "transparent"
        color: control.hovered ? control.palette.alternateBase : control.shaded ? control.palette.button : "transparent"
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
