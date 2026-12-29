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
    background: Rectangle {
        radius: 10
        color: popup.palette.window
        border.color: popup.palette.mid
    }

    component Option: Button {
        id: option
        height: 34
        font.pixelSize: 14
        background: Rectangle {
            radius: 6
            color: option.down ? option.palette.mid : option.hovered ? option.palette.button : option.palette.light
            border.color: option.visualFocus ? "white" : option.palette.mid
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }

    contentItem: Column {
        spacing: 13
        Item {
            width: parent.width
            height: 27
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Button color"
                color: popup.palette.windowText
                font.pixelSize: 16
                font.bold: true
            }
            Option {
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
                        border.color: popup.selected == swatch.modelData.color ? "white"
                                    : swatch.hovered || swatch.visualFocus ? "#bcbcc2" : "transparent"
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
                font.family: "monospace"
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
                    border.color: hex.activeFocus ? "white" : hex.palette.mid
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
            Option {
                objectName: "moreColors"
                width: 147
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
