pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

Popup {
    id: popup
    required property color selected
    readonly property bool editing: visible || dialog.visible
    signal picked(color value)

    readonly property var presets: [
        { name: "Red",    color: "#e90c26", light: "#ff531c", dark: "#cd0030", previous: "#ce2935" },
        { name: "Orange", color: "#ff6911", light: "#ffa70a", dark: "#ff4210", previous: "#ff8839" },
        { name: "Gold",   color: "#ffbf00", light: "#ffed39", dark: "#ff9000", previous: "#ffbf45" },
        { name: "Green",  color: "#24e961", light: "#99ff32", dark: "#00ba68", previous: "#65c98a" },
        { name: "Teal",   color: "#00e4d2", light: "#39ffc0", dark: "#00b5d3", previous: "#3ad4c3" },
        { name: "Mithril", color: "#3cdff5", light: "#a2fff6", dark: "#139ad8" },
        { name: "Blue",   color: "#1262ff", light: "#12aeff", dark: "#2634eb", previous: "#538fff" },
        { name: "Violet", color: "#8a26ff", light: "#c157ff", dark: "#5513e8", previous: "#a77bfa" },
        { name: "Pink",   color: "#ff2888", light: "#ff63cd", dark: "#f80062", previous: "#f071a7" }
    ]
    readonly property var activePreset: presets.find(preset => preset.color == selected)
    readonly property color light: activePreset?.light ?? Qt.lighter(selected, 1.16)
    readonly property color dark: activePreset?.dark ?? Qt.darker(selected, 1.12)

    modal: true
    dim: false
    focus: true
    padding: 16
    margins: 4
    width: 341
    onAboutToShow: hex.text = selected.toString().toUpperCase()
    onSelectedChanged: {
        if (!hex.activeFocus)
            hex.text = selected.toString().toUpperCase()
    }
    background: ForgePanel { compact: true }

    contentItem: Column {
        spacing: 13
        Item {
            width: parent.width
            height: 27
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Button color"
                color: popup.palette.brightText
                font.pixelSize: 16
                font.bold: true
            }
            ColorMenuButton {
                objectName: "resetColor"
                anchors.right: parent.right
                width: 60
                height: 27
                padding: 0
                text: "Reset"
                onClicked: popup.picked(popup.presets[0].color)
            }
        }

        Row {
            spacing: 6
            Repeater {
                model: popup.presets
                delegate: Button {
                    id: swatch
                    required property var modelData
                    objectName: "color" + modelData.name
                    Accessible.name: modelData.name
                    width: 29
                    height: 29
                    ToolTip.visible: hovered
                    ToolTip.delay: 450
                    ToolTip.text: modelData.name
                    background: Rectangle {
                        radius: height / 2
                        color: "transparent"
                        border.width: popup.selected == swatch.modelData.color ? 2 : 1
                        border.color: popup.selected == swatch.modelData.color ? popup.palette.brightText
                                    : swatch.hovered || swatch.visualFocus ? popup.palette.placeholderText : "transparent"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 3
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0; color: swatch.modelData.light }
                                GradientStop { position: 0.6; color: swatch.modelData.color }
                                GradientStop { position: 1; color: swatch.modelData.dark }
                            }
                        }
                    }
                    onClicked: popup.picked(modelData.color)
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
            }
        }
        Row {
            spacing: 10
            TextField {
                id: hex
                objectName: "hexColor"
                Accessible.name: "Hex button color"
                width: 152
                height: 34
                leftPadding: 36
                font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
                font.pixelSize: 15
                validator: RegularExpressionValidator { regularExpression: /#?[0-9a-fA-F]{6}/ }
                onTextEdited: {
                    if (acceptableInput)
                        popup.picked(text.startsWith("#") ? text : "#" + text)
                }
                onAccepted: popup.close()
                onActiveFocusChanged: {
                    if (!activeFocus)
                        text = popup.selected.toString().toUpperCase()
                }
                background: Rectangle {
                    radius: 6
                    color: hex.palette.base
                    border.color: hex.activeFocus ? hex.palette.brightText : hex.palette.mid
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 10
                        width: 17
                        height: 17
                        radius: 4
                        border.color: "#44ffffff"
                        color: popup.selected
                    }
                }
            }
            ColorMenuButton {
                objectName: "moreColors"
                width: 147
                highlighted: true
                text: "More colors…"
                onClicked: {
                    dialog.selectedColor = popup.selected
                    popup.close()
                    dialog.open()
                }
            }
        }
    }

    ColorEditor {
        id: dialog
        objectName: "colorDialog"
        onAccepted: popup.picked(selectedColor)
    }
}
