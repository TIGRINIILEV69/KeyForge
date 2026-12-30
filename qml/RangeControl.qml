pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

Item {
    id: root
    required property string label
    required property int minimum
    required property int maximum
    required property int value
    implicitHeight: 68

    Text {
        text: root.label
        color: root.palette.text
        font.pixelSize: 16
        font.bold: true
        anchors.verticalCenter: stepper.verticalCenter
    }

    component Step: Item {
        required property bool positive
        width: 36
        height: stepper.height
        x: positive ? stepper.width - width : 0
        readonly property color ink: !enabled ? palette.midlight : hover.hovered ? palette.brightText : palette.text
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 5
            color: (parent.positive ? stepper.up.pressed : stepper.down.pressed) ? Qt.tint(stepper.palette.highlight, "#88000000")
                  : hover.hovered && parent.enabled ? stepper.palette.alternateBase : "transparent"
        }
        Rectangle {
            width: 12
            height: 1.6
            radius: 1
            color: parent.ink
            anchors.centerIn: parent
        }
        Rectangle {
            visible: parent.positive
            width: 1.6
            height: 12
            radius: 1
            color: parent.ink
            anchors.centerIn: parent
        }
        HoverHandler {
            id: hover
            cursorShape: parent.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        }
    }

    SpinBox {
        id: stepper
        objectName: root.label + "Step"
        anchors.right: parent.right
        width: 114
        height: 34
        from: root.minimum
        to: root.maximum
        value: root.value
        onValueModified: root.value = value
        Accessible.name: root.label
        editable: true
        font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
        font.pixelSize: 16
        font.weight: Font.Bold
        background: Rectangle {
            color: stepper.palette.button
            radius: 7
            border.color: stepper.activeFocus ? stepper.palette.brightText : stepper.palette.mid
        }
        up.indicator: Step { positive: true }
        down.indicator: Step { positive: false }
    }

    Slider {
        id: slider
        objectName: root.label + "Slider"
        anchors.bottom: parent.bottom
        width: parent.width
        height: 30
        padding: 0
        from: root.minimum
        to: root.maximum
        value: root.value
        stepSize: 1
        snapMode: Slider.SnapAlways
        onMoved: root.value = Math.round(value)
        Accessible.name: root.label
        background: Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: slider.width
            height: 5
            radius: 2.5
            color: slider.palette.mid
            Rectangle {
                height: parent.height
                width: knob.x + knob.width / 2
                radius: 2.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: slider.palette.highlight }
                    GradientStop { position: 1; color: slider.palette.light }
                }
            }
        }
        handle: Item {
            id: knob
            width: 22
            height: 22
            x: Math.round(slider.visualPosition * (slider.width - width))
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                anchors.centerIn: parent
                width: 17
                height: 17
                rotation: 45
                radius: 3
                antialiasing: true
                color: slider.pressed ? Qt.tint(slider.palette.light, "#60ffffff") : slider.palette.light
                border.color: slider.visualFocus ? "white" : slider.palette.base
                border.width: 2
                scale: slider.pressed || slider.hovered ? 1.12 : 1
                Rectangle {
                    anchors.centerIn: parent
                    width: 7
                    height: 7
                    radius: 1
                    color: slider.palette.dark
                    border.color: Qt.tint(slider.palette.light, "#b0ffffff")
                    antialiasing: true
                }
            }
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
}
