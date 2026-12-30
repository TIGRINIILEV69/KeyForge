pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

// The two ordinary gradients also render on machines without a GPU.
Dialog {
    id: editor
    property color selectedColor
    property real saturation
    property real brightness

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: 334
    padding: 16
    modal: true
    focus: true
    standardButtons: Dialog.Ok | Dialog.Cancel
    title: "Button color"
    header: Label {
        text: editor.title
        color: editor.palette.brightText
        font.bold: true
        font.pixelSize: 16
        topPadding: 16
        leftPadding: 16
    }
    footer: DialogButtonBox {
        delegate: ColorMenuButton {
            id: dialogButton
            highlighted: editor.visible && editor.standardButton(Dialog.Ok) === dialogButton
        }
        spacing: 8
        padding: 16
        topPadding: 0
        background: null
    }
    onAboutToShow: {
        loadColor(selectedColor)
        field.forceActiveFocus()
    }

    function loadColor(color: color) {
        selectedColor = color
        hue.value = Math.max(0, color.hsvHue)
        saturation = color.hsvSaturation
        brightness = color.hsvValue
    }

    function updateColor() {
        selectedColor = Qt.hsva(hue.value, saturation, brightness, 1)
    }

    background: ForgePanel { compact: true }

    contentItem: Column {
        spacing: 10
        Item {
            id: field
            objectName: "colorPicker"
            width: parent.width
            height: 164
            activeFocusOnTab: true
            Accessible.name: "Saturation and brightness"
            Accessible.description: "Use left and right for saturation and up and down for brightness."
            function adjust(s: real, v: real) {
                editor.saturation = Math.max(0, Math.min(1, s))
                editor.brightness = Math.max(0, Math.min(1, v))
                editor.updateColor()
            }
            Keys.onLeftPressed: adjust(editor.saturation - 0.01, editor.brightness)
            Keys.onRightPressed: adjust(editor.saturation + 0.01, editor.brightness)
            Keys.onUpPressed: adjust(editor.saturation, editor.brightness + 0.01)
            Keys.onDownPressed: adjust(editor.saturation, editor.brightness - 0.01)
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "white" }
                    GradientStop { position: 1; color: Qt.hsva(hue.value, 1, 1, 1) }
                }
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: "black" }
                }
                border.color: field.activeFocus ? field.palette.brightText : field.palette.mid
            }
            Rectangle {
                x: editor.saturation * field.width - radius
                y: (1 - editor.brightness) * field.height - radius
                width: 14
                height: 14
                radius: 7
                color: editor.selectedColor
                border.color: "white"
                border.width: 2
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -1
                    radius: width / 2
                    border.color: "black"
                    color: "transparent"
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.CrossCursor
                onPressed: mouse => {
                    field.forceActiveFocus()
                    field.adjust(mouse.x / width, 1 - mouse.y / height)
                }
                onPositionChanged: mouse => field.adjust(mouse.x / width, 1 - mouse.y / height)
            }
        }

        Slider {
            id: hue
            width: parent.width
            height: 25
            padding: 0
            stepSize: 1 / 360
            Accessible.name: "Hue"
            onMoved: editor.updateColor()
            background: Rectangle {
                x: hue.handle.width / 2
                width: hue.width - hue.handle.width
                anchors.verticalCenter: parent.verticalCenter
                height: 12
                radius: 6
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#f00" }
                    GradientStop { position: 1/6; color: "#ff0" }
                    GradientStop { position: 2/6; color: "#0f0" }
                    GradientStop { position: 3/6; color: "#0ff" }
                    GradientStop { position: 4/6; color: "#00f" }
                    GradientStop { position: 5/6; color: "#f0f" }
                    GradientStop { position: 1; color: "#f00" }
                }
            }
            handle: Rectangle {
                x: hue.visualPosition * (hue.width - width)
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                height: 18
                radius: 9
                color: Qt.hsva(hue.value, 1, 1, 1)
                border.color: "white"
                border.width: hue.visualFocus ? 3 : 2
            }
        }

        Row {
            spacing: 8
            ComboBox {
                id: mode
                objectName: "colorFormat"
                Accessible.name: "Color format"
                width: 80
                height: 36
                font.pixelSize: 14
                indicator: Image {
                    anchors.right: parent.right
                    anchors.rightMargin: 9
                    anchors.verticalCenter: parent.verticalCenter
                    source: "../assets/icons/arrow.svg"
                    sourceSize: Qt.size(14, 14)
                    rotation: mode.popup.visible ? 180 : 0
                }
                background: Rectangle {
                    radius: 6
                    color: mode.hovered ? mode.palette.light : mode.palette.alternateBase
                    border.color: mode.activeFocus ? mode.palette.brightText : mode.palette.mid
                }
                model: ["Hex", "RGB", "HSV", "HSL"]
            }
            TextField {
                id: input
                objectName: "colorInput"
                Accessible.name: mode.currentText + " color"
                width: 170
                height: 36
                font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
                font.pixelSize: 14
                background: Rectangle {
                    radius: 6
                    color: input.palette.base
                    border.color: input.activeFocus ? input.palette.brightText : input.palette.mid
                }
                selectByMouse: true
                readonly property string formatted: {
                    const c = editor.selectedColor
                    if (mode.currentIndex === 0)
                        return c.toString().toUpperCase()
                    if (mode.currentIndex === 1)
                        return [c.r, c.g, c.b].map(n => Math.round(n * 255)).join(", ")
                    const hsv = mode.currentIndex === 2
                    return [Math.round(hue.value * 360),
                            Math.round((hsv ? c.hsvSaturation : c.hslSaturation) * 100),
                            Math.round((hsv ? c.hsvValue : c.hslLightness) * 100)].join(", ")
                }
                text: formatted
                ToolTip.visible: hovered && mode.currentIndex > 0
                ToolTip.text: mode.currentIndex === 1 ? "Red, green, blue (0–255)"
                            : "Hue (0–360), saturation (0–100), " + (mode.currentIndex === 2 ? "value" : "lightness") + " (0–100)"
                onEditingFinished: {
                    if (text === formatted)
                        return
                    const values = text.trim().split(/[, ]+/).map(Number)
                    if (mode.currentIndex === 0 && /^#?[0-9a-fA-F]{6}$/.test(text)) {
                        editor.loadColor(text.startsWith("#") ? text : "#" + text)
                    } else if (values.length === 3 && values.every(n => Number.isInteger(n) && n >= 0)) {
                        const [a, b, c] = values
                        if (mode.currentIndex === 1 && Math.max(a, b, c) <= 255)
                            editor.loadColor(Qt.rgba(a / 255, b / 255, c / 255, 1))
                        else if (mode.currentIndex >= 2 && a <= 360 && b <= 100 && c <= 100)
                            editor.loadColor(mode.currentIndex === 2 ? Qt.hsva(a/360, b/100, c/100, 1)
                                                                    : Qt.hsla(a/360, b/100, c/100, 1))
                    }
                    text = Qt.binding(() => formatted)
                }
            }
            Rectangle {
                width: 36
                height: 36
                radius: 6
                color: editor.selectedColor
                border.color: "#66ffffff"
            }
        }
    }
}
