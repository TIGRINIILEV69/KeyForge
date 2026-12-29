import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control
    font.pixelSize: 14
    background: Rectangle {
        implicitHeight: 34
        radius: 6
        color: control.down ? control.palette.base
             : control.hovered ? control.palette.light : control.palette.alternateBase
        border.color: control.visualFocus || control.hovered ? control.palette.brightText
                    : control.highlighted ? control.palette.midlight : control.palette.mid
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
