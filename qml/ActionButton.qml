import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Controls.impl

Button {
    id: control
    required property string glyph
    property bool primary: false
    readonly property color accent: palette.highlight
    readonly property color ink: ApplicationWindow.window.contentItem.palette.highlightedText
    readonly property color shine: primary ? palette.light : Qt.lighter(accent, 1.12)

    height: 50
    spacing: 9
    padding: 0
    font.bold: true
    font.pixelSize: 16
    icon.source: "../assets/icons/" + glyph + ".svg"
    icon.width: primary ? 24 : 20
    icon.height: primary ? 24 : 20
    icon.color: ink
    palette.buttonText: ink
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    background: Rectangle {
        radius: 8
        border.color: control.visualFocus ? "white" : Qt.tint(control.shine, "#50ffffff")
        border.width: control.visualFocus ? 2 : 1
        gradient: Gradient {
            GradientStop { position: 0; color: control.down ? control.palette.dark : control.shine }
            GradientStop {
                position: control.hovered ? 0.75 : 0.52
                color: control.down ? control.palette.dark : control.accent
            }
            GradientStop { position: 1; color: control.down ? control.accent : control.palette.dark }
        }
        Rectangle {
            visible: !control.down
            x: 7
            y: 1
            width: parent.width - 14
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.5; color: "#9affffff" }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        Row {
            visible: control.primary
            anchors.centerIn: parent
            spacing: parent.width - 80
            opacity: 0.76
            ColorImage { source: "../assets/icons/engraving.svg"; color: control.ink }
            ColorImage { source: "../assets/icons/engraving.svg"; color: control.ink; mirror: true }
        }
    }
}
